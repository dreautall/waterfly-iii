import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

const MethodChannel _channel = MethodChannel(
  'waterflyiii/secure_storage_persistence',
);

enum SecureStorageLock { operations, notificationKey, notificationProcessing }

final Map<SecureStorageLock, Future<void>> _pendingLocks =
    <SecureStorageLock, Future<void>>{};

Future<T> withSecureStorageLock<T>(
  SecureStorageLock lock,
  Future<T> Function() action,
) async {
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    final String? token = await _channel.invokeMethod<String>(
      'acquire',
      <String, String>{'name': lock.name},
    );
    if (token == null) {
      throw PlatformException(
        code: 'secure_storage_lock_failed',
        message: 'Secure storage did not grant a lock.',
      );
    }
    try {
      return await action();
    } finally {
      await _channel.invokeMethod<void>('release', <String, String>{
        'name': lock.name,
        'token': token,
      });
    }
  }

  final Future<void> previous = _pendingLocks[lock] ?? Future<void>.value();
  final Completer<void> released = Completer<void>();
  _pendingLocks[lock] = released.future;
  await previous;
  try {
    return await action();
  } finally {
    released.complete();
    if (identical(_pendingLocks[lock], released.future)) {
      unawaited(_pendingLocks.remove(lock));
    }
  }
}

Future<void> persistSecureStorage() async {
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    await _channel.invokeMethod<void>('persist');
  }
}
