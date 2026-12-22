import 'dart:io';
import 'dart:convert';

import 'package:sqflite_sqlcipher/sqflite.dart';
import 'package:waterfly_secure_storage/waterfly_secure_storage.dart';
import 'package:waterflyiii/data/database/database_key_store.dart';
import 'package:waterflyiii/data/database/database_provider.dart';
import 'package:waterflyiii/data/database/sqlcipher_database_provider.dart';
import 'package:waterflyiii/notifications/data/migrations/notification_database_schema.dart';

class NotificationDatabaseProvider {
  static const String databaseName = 'waterfly_notifications.db';
  static const String keyName = 'notification_database_key';

  static DatabaseProvider<Database> create() => _ActiveNotificationDatabase();

  static Future<void> verify(DatabaseProvider<Database> provider) async {
    final Database database = await provider.database;
    final List<Map<String, Object?>> result = await database.rawQuery(
      'PRAGMA quick_check',
    );
    if (result.length != 1 || result.single.values.single != 'ok') {
      throw NotificationStorageException(
        'Notification database integrity check failed: $result',
      );
    }
  }

  static DatabaseProvider<Database> generation(
    String? generation,
  ) => SqlcipherDatabaseProvider(
    databaseName: fileName(generation),
    schema: NotificationDatabaseSchema.schema,
    keyStore: SecureDatabaseKeyStore(
      keyName: generation == null ? keyName : '${keyName}_$generation',
      databaseExists: () async {
        final String directory = await getDatabasesPath();
        await Directory(directory).create(recursive: true);
        // exists() can return false on an I/O error. Listing must succeed before
        // treating a missing key as a new database initialization.
        return Directory(directory)
            .list(followLinks: false)
            .any(
              (FileSystemEntity entry) =>
                  entry.path ==
                  File.fromUri(
                    Directory(directory).uri.resolve(fileName(generation)),
                  ).path,
            );
      },
      initializationLock: CallbackDatabaseKeyInitializationLock(
        synchronized: _withKeyInitializationLock,
      ),
    ),
  );

  static String fileName(String? generation) => generation == null
      ? databaseName
      : 'waterfly_notifications.$generation.db';

  static Future<File> get activeFile async => File.fromUri(
    Directory(
      await getDatabasesPath(),
    ).uri.resolve('waterfly_notifications.active'),
  );

  static Future<String?> activeGeneration() async {
    final Directory directory = Directory(await getDatabasesPath());
    await directory.create(recursive: true);
    final File pointer = await activeFile;
    if (!await directory.list().any(
      (FileSystemEntity entry) => entry.path == pointer.path,
    )) {
      return null;
    }
    final Object? data = jsonDecode(await pointer.readAsString());
    if (data is! Map<String, dynamic> ||
        data['generation'] is! String ||
        !RegExp(r'^[a-f0-9]{32}$').hasMatch(data['generation'] as String)) {
      throw const FormatException('Invalid notification storage generation.');
    }
    return data['generation'] as String;
  }

  static Future<T> _withKeyInitializationLock<T>(Future<T> Function() action) =>
      withSecureStorageLock(SecureStorageLock.notificationKey, action);
}

class NotificationStorageException implements Exception {
  const NotificationStorageException(this.cause);
  final Object cause;

  @override
  String toString() => 'Notification storage could not be opened: $cause';
}

class _ActiveNotificationDatabase implements DatabaseProvider<Database> {
  String? _generation;
  DatabaseProvider<Database>? _provider;

  @override
  Future<Database> get database async {
    try {
      final String? generation =
          await NotificationDatabaseProvider.activeGeneration();
      if (_provider == null || generation != _generation) {
        _provider = NotificationDatabaseProvider.generation(generation);
        _generation = generation;
      }
      return await _provider!.database;
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(
        NotificationStorageException(error),
        stackTrace,
      );
    }
  }
}
