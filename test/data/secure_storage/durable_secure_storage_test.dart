import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:waterflyiii/data/database/database_key_store.dart';
import 'package:waterflyiii/data/secure_storage/durable_secure_storage.dart';

import '../../support/mock_secure_storage_persistence.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const MethodChannel storageChannel = MethodChannel(
    'plugins.it_nomads.com/flutter_secure_storage',
  );
  late Map<String, String> memory;
  late List<String> operations;

  setUp(() {
    memory = <String, String>{};
    operations = <String>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(storageChannel, (MethodCall call) async {
          final Map<Object?, Object?> arguments =
              call.arguments as Map<Object?, Object?>;
          final String key = arguments['key']! as String;
          expect(arguments['options'], containsPair('resetOnError', 'false'));
          expect(
            arguments['options'],
            containsPair('migrateOnAlgorithmChange', 'false'),
          );
          operations.add(call.method);
          switch (call.method) {
            case 'read':
              return memory[key];
            case 'write':
              memory[key] = arguments['value']! as String;
              return null;
            default:
              throw StateError('Unexpected storage operation: ${call.method}');
          }
        });
  });

  tearDown(() {
    clearSecureStoragePersistenceMock();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(storageChannel, null);
  });

  test('does not acknowledge a write until persistence completes', () async {
    mockSecureStoragePersistence(
      persist: () async {
        operations.add('persist');
        expect(memory['database-key'], 'synthetic-key');
      },
    );

    await const DurableSecureStorage().write(
      key: 'database-key',
      value: 'synthetic-key',
    );

    expect(operations, <String>['write', 'persist']);
  });

  test('queues overlapping operations until the owner releases', () async {
    final Completer<void> entered = Completer<void>();
    final Completer<void> release = Completer<void>();
    bool first = true;
    mockSecureStoragePersistence(
      persist: () async {
        operations.add('persist');
        if (first) {
          first = false;
          entered.complete();
          await release.future;
        }
      },
    );
    final Future<void> firstWrite = const DurableSecureStorage().write(
      key: 'first',
      value: 'one',
    );
    await entered.future;
    final Future<void> secondWrite = const DurableSecureStorage().write(
      key: 'second',
      value: 'two',
    );
    await Future<void>.delayed(Duration.zero);
    expect(memory, <String, String>{'first': 'one'});
    release.complete();
    await Future.wait(<Future<void>>[firstWrite, secondWrite]);
    expect(memory, <String, String>{'first': 'one', 'second': 'two'});
    expect(operations, <String>['write', 'persist', 'write', 'persist']);
  });

  test(
    'failed persistence blocks key creation and retries the retained key',
    () async {
      bool diskUnavailable = true;
      mockSecureStoragePersistence(
        persist: () async {
          operations.add('persist');
          if (diskUnavailable && memory.containsKey('database-key')) {
            throw PlatformException(code: 'secure_storage_persistence_failed');
          }
        },
      );
      final SecureDatabaseKeyStore store = SecureDatabaseKeyStore(
        keyName: 'database-key',
        databaseExists: () async => false,
        initializationLock: CallbackDatabaseKeyInitializationLock(
          synchronized: _sequential,
        ),
      );

      await expectLater(
        store.loadOrCreate(),
        throwsA(
          isA<PlatformException>().having(
            (PlatformException error) => error.code,
            'code',
            'secure_storage_persistence_failed',
          ),
        ),
      );
      final String retainedKey = memory['database-key']!;
      diskUnavailable = false;

      expect(await store.loadOrCreate(), retainedKey);
      expect(
        operations.where((String operation) => operation == 'write'),
        hasLength(1),
      );
      expect(operations.last, 'persist');
    },
  );
}

Future<T> _sequential<T>(Future<T> Function() operation) => operation();
