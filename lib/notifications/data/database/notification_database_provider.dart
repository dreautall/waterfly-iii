import 'dart:io';

import 'package:sqflite_sqlcipher/sqflite.dart';
import 'package:waterfly_secure_storage/waterfly_secure_storage.dart';
import 'package:waterflyiii/data/database/database_key_store.dart';
import 'package:waterflyiii/data/database/database_provider.dart';
import 'package:waterflyiii/data/database/sqlcipher_database_provider.dart';
import 'package:waterflyiii/notifications/data/migrations/notification_database_schema.dart';

class NotificationDatabaseProvider {
  static const String databaseName = 'waterfly_notifications.db';
  static const String keyName = 'notification_database_key';

  static DatabaseProvider<Database> create() => SqlcipherDatabaseProvider(
    databaseName: databaseName,
    schema: NotificationDatabaseSchema.schema,
    keyStore: SecureDatabaseKeyStore(
      keyName: keyName,
      databaseExists: () async {
        final String directory = await getDatabasesPath();
        await Directory(directory).create(recursive: true);
        // exists() can return false on an I/O error. Listing must succeed before
        // treating a missing key as a new database initialization.
        return Directory(directory)
            .list(followLinks: false)
            .any(
              (FileSystemEntity entry) =>
                  entry.path == '$directory/$databaseName',
            );
      },
      initializationLock: CallbackDatabaseKeyInitializationLock(
        synchronized: _withKeyInitializationLock,
      ),
    ),
  );

  static Future<T> _withKeyInitializationLock<T>(Future<T> Function() action) =>
      withSecureStorageLock(SecureStorageLock.notificationKey, action);
}
