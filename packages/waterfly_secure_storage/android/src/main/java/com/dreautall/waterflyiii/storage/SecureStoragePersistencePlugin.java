package com.dreautall.waterflyiii.storage;

import android.content.Context;
import android.system.ErrnoException;
import android.system.Os;
import android.system.OsConstants;
import android.util.Log;
import java.io.File;
import java.io.FileDescriptor;
import java.io.FileInputStream;
import java.io.IOException;
import java.util.ArrayDeque;
import java.util.HashMap;
import java.util.Map;
import java.util.UUID;
import io.flutter.embedding.engine.plugins.FlutterPlugin;
import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel;
import io.flutter.plugin.common.StandardMethodCodec;

public final class SecureStoragePersistencePlugin
        implements FlutterPlugin, MethodChannel.MethodCallHandler {
    private static final String TAG = "SecureStoragePersistence";
    // These are the default-namespace files used by the pinned storage plugin.
    private static final String[] PREFERENCES = {
        "FlutterSecureKeyStorage",
        "FlutterSecureStorage",
        "FlutterSecureStorageConfiguration:FlutterSecureStorage",
        "FlutterSecureStorageConfiguration"
    };
    private Context context;
    private MethodChannel channel;
    private volatile boolean detached;
    private static final Map<String, LockState> LOCKS = new HashMap<>();

    private static final class Request {
        final SecureStoragePersistencePlugin engine;
        final MethodChannel.Result result;

        Request(SecureStoragePersistencePlugin engine, MethodChannel.Result result) {
            this.engine = engine;
            this.result = result;
        }
    }

    private static final class LockState {
        SecureStoragePersistencePlugin owner;
        String token;
        boolean abandoned;
        final ArrayDeque<Request> waiting = new ArrayDeque<>();
    }

    @Override
    public void onAttachedToEngine(FlutterPluginBinding binding) {
        context = binding.getApplicationContext();
        detached = false;
        channel = new MethodChannel(
            binding.getBinaryMessenger(),
            "waterflyiii/secure_storage_persistence",
            StandardMethodCodec.INSTANCE,
            binding.getBinaryMessenger().makeBackgroundTaskQueue()
        );
        channel.setMethodCallHandler(this);
    }

    @Override
    public void onDetachedFromEngine(FlutterPluginBinding binding) {
        channel.setMethodCallHandler(null);
        detached = true;
        synchronized (LOCKS) {
            for (LockState lock : LOCKS.values()) {
                lock.waiting.removeIf(request -> request.engine == this);
                if (lock.owner == this) {
                    // The dependency's worker can still finish queued writes after
                    // engine destruction. Do not give another engine ownership.
                    lock.owner = null;
                    lock.token = null;
                    lock.abandoned = true;
                    Log.e(TAG, "Secure-storage lock owner was destroyed; restart required.");
                    while (!lock.waiting.isEmpty()) {
                        lock.waiting.removeFirst().result.error(
                            "secure_storage_lock_abandoned",
                            "A storage operation was interrupted. Fully restart the app.",
                            null
                        );
                    }
                }
            }
        }
    }

    @Override
    public void onMethodCall(MethodCall call, MethodChannel.Result result) {
        try {
            switch (call.method) {
                case "acquire":
                    acquire(call.argument("name"), result);
                    return;
                case "release":
                    release(call.argument("name"), call.argument("token"));
                    result.success(null);
                    return;
                case "persist":
                    persist();
                    result.success(null);
                    return;
                case "syncNotificationGeneration":
                    File pointer = context.getDatabasePath("waterfly_notifications.active");
                    try (FileInputStream input = new FileInputStream(pointer)) {
                        input.getFD().sync();
                    }
                    syncDirectory(pointer.getParentFile());
                    result.success(null);
                    return;
                default:
                    result.notImplemented();
            }
        } catch (IOException | ErrnoException | RuntimeException error) {
            Log.e(TAG, "Secure-storage operation failed", error);
            result.error(
                (call.method.equals("persist") || call.method.equals("syncNotificationGeneration"))
                    ? "secure_storage_persistence_failed" : "secure_storage_lock_failed",
                error.getMessage(),
                null
            );
        }
    }

    private void acquire(String name, MethodChannel.Result result) {
        if (!("operations".equals(name) || "notificationKey".equals(name)
                || "notificationProcessing".equals(name))) {
            throw new IllegalArgumentException("Invalid secure-storage lock request.");
        }
        synchronized (LOCKS) {
            if (detached) {
                throw new IllegalStateException("The storage engine was destroyed.");
            }
            LockState lock = LOCKS.computeIfAbsent(name, ignored -> new LockState());
            if (lock.abandoned) {
                Log.e(TAG, "Secure-storage lock is abandoned; restart required.");
                result.error(
                    "secure_storage_lock_abandoned",
                    "A storage operation was interrupted. Fully restart the app.",
                    null
                );
            } else if (lock.owner == null) {
                grant(lock, new Request(this, result));
            } else {
                lock.waiting.addLast(new Request(this, result));
            }
        }
    }

    private static void grant(LockState lock, Request request) {
        lock.owner = request.engine;
        lock.token = UUID.randomUUID().toString();
        request.result.success(lock.token);
    }

    private void release(String name, String token) {
        synchronized (LOCKS) {
            LockState lock = LOCKS.get(name);
            if (lock == null || lock.owner != this || !lock.token.equals(token)) {
                throw new IllegalStateException("Secure-storage lock ownership does not match.");
            }
            lock.owner = null;
            lock.token = null;
            while (!lock.waiting.isEmpty()) {
                Request request = lock.waiting.removeFirst();
                if (!request.engine.detached) {
                    grant(lock, request);
                    break;
                }
            }
        }
    }

    private void persist() throws IOException, ErrnoException {
        File directory = new File(context.getApplicationInfo().dataDir, "shared_prefs");
        for (String name : PREFERENCES) {
            if (!context.getSharedPreferences(name, Context.MODE_PRIVATE).edit().commit()) {
                throw new IOException("Secure-storage persistence failed: " + name);
            }
            checkBackup(directory, name);
            try (FileInputStream input = new FileInputStream(new File(directory, name + ".xml"))) {
                input.getFD().sync();
            }
        }
        syncDirectory(directory);
        for (String name : PREFERENCES) {
            checkBackup(directory, name);
        }
    }

    private static void syncDirectory(File directory) throws IOException, ErrnoException {
        FileDescriptor descriptor = Os.open(directory.getPath(), OsConstants.O_RDONLY, 0);
        try {
            if (!OsConstants.S_ISDIR(Os.fstat(descriptor).st_mode)) {
                throw new IOException("The secure-storage parent is not a directory.");
            }
            Os.fsync(descriptor);
        } finally {
            Os.close(descriptor);
        }
    }

    private static void checkBackup(File directory, String name) throws IOException, ErrnoException {
        File backup = new File(directory, name + ".xml.bak");
        try {
            Os.lstat(backup.getPath());
        } catch (ErrnoException error) {
            if (error.errno == OsConstants.ENOENT) {
                return;
            }
            throw error;
        }
        throw new IOException(
            "Secure-storage transaction backup remains: " + name
                + ".xml.bak. Restore storage access and fully restart the app."
        );
    }
}
