import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_sqlcipher/sqflite.dart';
import 'package:waterflyiii/data/database/database_key_store.dart';
import 'package:waterflyiii/data/database/database_schema.dart';
import 'package:waterflyiii/data/database/sqlcipher_database_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const MethodChannel channel = MethodChannel(
    'com.davidmartos96.sqflite_sqlcipher',
  );
  late int openCount;

  setUp(() {
    openCount = 0;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall call) async {
          if (call.method == 'getDatabasesPath') return '/storage-repro';
          if (call.method == 'openDatabase') {
            openCount++;
            throw PlatformException(
              code: 'sqlite_error',
              message: 'open_failed',
            );
          }
          throw StateError('Unexpected SQLCipher operation: ${call.method}');
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('retries native opening after a failed opening attempt', () async {
    final SqlcipherDatabaseProvider provider = _provider(
      _CallbackKeyStore(() async => 'synthetic-key'),
      'native-retry.db',
    );

    await expectLater(provider.database, throwsA(isA<DatabaseException>()));
    await expectLater(provider.database, throwsA(isA<DatabaseException>()));

    expect(openCount, 2);
  });

  test(
    'shares concurrent attempts and retries after a key-read failure',
    () async {
      final Completer<String> pendingKey = Completer<String>();
      int keyReads = 0;
      final StateError failure = StateError('Key unavailable');
      final SqlcipherDatabaseProvider provider = _provider(
        _CallbackKeyStore(() {
          keyReads++;
          return keyReads == 1
              ? pendingKey.future
              : Future<String>.error(failure);
        }),
        'key-retry.db',
      );
      final Future<Database> first = provider.database;
      final Future<Database> second = provider.database;
      expect(identical(first, second), isTrue);
      final Future<void> firstFailure = expectLater(
        first,
        throwsA(same(failure)),
      );
      final Future<void> secondFailure = expectLater(
        second,
        throwsA(same(failure)),
      );
      pendingKey.completeError(failure);
      await Future.wait(<Future<void>>[firstFailure, secondFailure]);

      expect(keyReads, 1);
      await expectLater(provider.database, throwsA(same(failure)));
      expect(keyReads, 2);
      expect(openCount, 0);
    },
  );
}

SqlcipherDatabaseProvider _provider(DatabaseKeyStore keyStore, String name) =>
    SqlcipherDatabaseProvider(
      databaseName: name,
      keyStore: keyStore,
      schema: DatabaseSchema<Database>(
        version: 1,
        onCreate: (Database database, int version) async {},
        onUpgrade: (Database database, int oldVersion, int newVersion) async {},
      ),
    );

class _CallbackKeyStore implements DatabaseKeyStore {
  const _CallbackKeyStore(this._read);

  final Future<String> Function() _read;

  @override
  Future<String> loadOrCreate() => _read();
}
