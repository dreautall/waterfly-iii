import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:waterflyiii/data/database/database_key_store.dart';

import '../../support/mock_secure_storage_persistence.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(mockSecureStoragePersistence);
  tearDown(clearSecureStoragePersistenceMock);

  test(
    'secure-storage decryption errors propagate without generating a key',
    () async {
      const MethodChannel channel = MethodChannel(
        'plugins.it_nomads.com/flutter_secure_storage',
      );
      int writeCount = 0;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall call) {
            final Map<Object?, Object?> arguments =
                call.arguments as Map<Object?, Object?>;
            expect(arguments['options'], containsPair('resetOnError', 'false'));
            expect(
              arguments['options'],
              containsPair('migrateOnAlgorithmChange', 'false'),
            );
            if (call.method == 'read') {
              throw PlatformException(code: 'decrypt_failed');
            }
            if (call.method == 'write') writeCount++;
            throw StateError(
              'Unexpected secure-storage operation: ${call.method}',
            );
          });
      try {
        final SecureDatabaseKeyStore store = SecureDatabaseKeyStore(
          keyName: 'database-key',
          databaseExists: () async => false,
          storage: FlutterSecureDatabaseKeyStorage(
            secureStorage: const FlutterSecureStorage(),
          ),
          initializationLock: CallbackDatabaseKeyInitializationLock(
            synchronized: _SerialKeyInitializationCoordinator().synchronized,
          ),
        );

        await expectLater(
          store.loadOrCreate(),
          throwsA(
            isA<PlatformException>().having(
              (PlatformException error) => error.code,
              'code',
              'decrypt_failed',
            ),
          ),
        );
        expect(writeCount, 0);
      } finally {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, null);
      }
    },
  );

  test('serializes key creation across independent store instances', () async {
    final _DelayedDatabaseKeyStorage storage = _DelayedDatabaseKeyStorage();
    final _SerialKeyInitializationCoordinator coordinator =
        _SerialKeyInitializationCoordinator();
    final SecureDatabaseKeyStore first = SecureDatabaseKeyStore(
      keyName: 'database-key',
      databaseExists: () async => false,
      storage: storage,
      initializationLock: CallbackDatabaseKeyInitializationLock(
        synchronized: coordinator.synchronized,
      ),
    );
    final SecureDatabaseKeyStore second = SecureDatabaseKeyStore(
      keyName: 'database-key',
      databaseExists: () async => false,
      storage: storage,
      initializationLock: CallbackDatabaseKeyInitializationLock(
        synchronized: coordinator.synchronized,
      ),
    );

    final List<String> keys = await Future.wait(<Future<String>>[
      first.loadOrCreate(),
      second.loadOrCreate(),
    ]);

    expect(keys.toSet(), hasLength(1));
    expect(storage.writeCount, 1);
    expect(await storage.read('database-key'), keys.first);
  });
  test('does not replace a missing key for an existing database', () async {
    final _DelayedDatabaseKeyStorage storage = _DelayedDatabaseKeyStorage();
    final SecureDatabaseKeyStore store = SecureDatabaseKeyStore(
      keyName: 'database-key',
      databaseExists: () async => true,
      storage: storage,
      initializationLock: CallbackDatabaseKeyInitializationLock(
        synchronized: _SerialKeyInitializationCoordinator().synchronized,
      ),
    );

    await expectLater(store.loadOrCreate(), throwsStateError);
    expect(storage.writeCount, 0);
    expect(await storage.read('database-key'), isNull);
  });

  test('preserves a retained key when its database already exists', () async {
    final _DelayedDatabaseKeyStorage storage = _DelayedDatabaseKeyStorage();
    await storage.write('database-key', 'synthetic-retained-key');
    final SecureDatabaseKeyStore store = SecureDatabaseKeyStore(
      keyName: 'database-key',
      databaseExists: () async => true,
      storage: storage,
      initializationLock: CallbackDatabaseKeyInitializationLock(
        synchronized: _SerialKeyInitializationCoordinator().synchronized,
      ),
    );

    expect(await store.loadOrCreate(), 'synthetic-retained-key');
    expect(storage.writeCount, 1);
  });

  test(
    'does not create a key when database existence cannot be checked',
    () async {
      final _DelayedDatabaseKeyStorage storage = _DelayedDatabaseKeyStorage();
      final StateError failure = StateError('Database path unavailable');
      final SecureDatabaseKeyStore store = SecureDatabaseKeyStore(
        keyName: 'database-key',
        databaseExists: () async => throw failure,
        storage: storage,
        initializationLock: CallbackDatabaseKeyInitializationLock(
          synchronized: _SerialKeyInitializationCoordinator().synchronized,
        ),
      );

      await expectLater(store.loadOrCreate(), throwsA(same(failure)));
      expect(storage.writeCount, 0);
    },
  );
  test('releases the initialization lock after a failure', () async {
    final _SerialKeyInitializationCoordinator coordinator =
        _SerialKeyInitializationCoordinator();
    final CallbackDatabaseKeyInitializationLock lock =
        CallbackDatabaseKeyInitializationLock(
          synchronized: coordinator.synchronized,
        );

    await expectLater(
      lock.synchronized<void>(() async => throw StateError('failed')),
      throwsStateError,
    );

    expect(await lock.synchronized(() async => 'acquired'), 'acquired');
  });
}

class _SerialKeyInitializationCoordinator {
  Future<void> _pending = Future<void>.value();

  Future<T> synchronized<T>(Future<T> Function() action) {
    final Future<T> result = _pending.then((_) => action());
    _pending = result.then<void>((_) {}, onError: (_, _) {});
    return result;
  }
}

class _DelayedDatabaseKeyStorage implements DatabaseKeyStorage {
  String? _value;
  int writeCount = 0;

  @override
  Future<String?> read(String key) async {
    await Future<void>.delayed(const Duration(milliseconds: 20));
    return _value;
  }

  @override
  Future<void> write(String key, String value) async {
    await Future<void>.delayed(const Duration(milliseconds: 20));
    _value = value;
    writeCount++;
  }
}
