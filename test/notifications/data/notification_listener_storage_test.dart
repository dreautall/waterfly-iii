import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logging/logging.dart';
import 'package:waterflyiii/notifications/data/database/notification_database_provider.dart';
import 'package:waterflyiii/notificationlistener.dart';
import 'package:waterflyiii/notifications/domain/definitions/notification_context.dart';

import '../../support/mock_secure_storage_persistence.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const MethodChannel sql = MethodChannel(
    'com.davidmartos96.sqflite_sqlcipher',
  );
  const MethodChannel notifications = MethodChannel(
    'dexterous.com/flutter/local_notifications',
  );

  test(
    'history integrity failure stops actual listener processing before definitions or intents',
    () async {
      final Directory directory = await Directory.systemTemp.createTemp(
        'notification-listener-integrity-',
      );
      final List<String> queries = <String>[];
      final List<MethodCall> posted = <MethodCall>[];
      final List<LogRecord> failures = <LogRecord>[];
      final StreamSubscription<LogRecord> subscription = Logger(
        'NotificationListener',
      ).onRecord.listen(failures.add);
      FlutterSecureStorage.setMockInitialValues(<String, String>{
        'notification_database_key': 'retained-test-key',
      });
      AndroidFlutterLocalNotificationsPlugin.registerWith();
      mockSecureStoragePersistence();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(sql, (MethodCall call) async {
            final Map<Object?, Object?> args = call.arguments is Map
                ? call.arguments as Map<Object?, Object?>
                : <Object?, Object?>{};
            switch (call.method) {
              case 'getDatabasesPath':
                return directory.path;
              case 'openDatabase':
                return <String, Object?>{'id': 42};
              case 'query':
                final String query = args['sql']! as String;
                queries.add(query);
                if (query == 'PRAGMA user_version') {
                  return <Map<String, Object?>>[
                    <String, Object?>{'user_version': 5},
                  ];
                }
                if (query == 'PRAGMA quick_check') {
                  return <Map<String, Object?>>[
                    <String, Object?>{
                      'quick_check':
                          'notification_history: database disk image is malformed',
                    },
                  ];
                }
                throw StateError(
                  'Listener must not query definitions or execute intents after failed integrity check: $query',
                );
              case 'closeDatabase':
                return null;
              default:
                throw StateError('Unexpected database call: ${call.method}');
            }
          });
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(notifications, (MethodCall call) async {
            posted.add(call);
            return null;
          });
      addTearDown(() async {
        await subscription.cancel();
        clearSecureStoragePersistenceMock();
        for (final MethodChannel channel in <MethodChannel>[
          sql,
          notifications,
        ]) {
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
              .setMockMethodCallHandler(channel, null);
        }
        await directory.delete(recursive: true);
      });

      await processDebugNotification(
        NotificationContext(
          applicationId: 'com.example.bank',
          title: 'Payment received',
          body: 'A new payment',
          receivedAt: DateTime.utc(2026, 11, 30),
        ),
      );

      expect(queries, contains('PRAGMA quick_check'));
      expect(
        queries.any(
          (String query) => query.contains('notification_definitions'),
        ),
        isFalse,
      );
      expect(
        failures.any(
          (LogRecord record) =>
              record.message == 'Error loading notification definitions' &&
              record.error is NotificationStorageException,
        ),
        isTrue,
      );
      expect(
        posted.where(
          (MethodCall call) =>
              call.method == 'show' &&
              (call.arguments as Map<Object?, Object?>)['title'] !=
                  'Notification processing paused',
        ),
        isEmpty,
      );
    },
  );
}
