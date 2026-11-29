import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:waterflyiii/auth.dart';

import 'support/mock_secure_storage_persistence.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(mockSecureStoragePersistence);
  tearDown(clearSecureStoragePersistenceMock);

  test('stored sign-in publishes credential decryption errors', () async {
    const MethodChannel channel = MethodChannel(
      'plugins.it_nomads.com/flutter_secure_storage',
    );
    final List<String> operations = <String>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall call) {
          operations.add(call.method);
          throw PlatformException(code: 'decrypt_failed');
        });
    final FireflyService service = FireflyService();
    int notifications = 0;
    service.addListener(() => notifications++);
    try {
      expect(await service.signInFromStorage(), isFalse);
      expect(
        service.storageSignInException,
        isA<PlatformException>().having(
          (PlatformException error) => error.code,
          'code',
          'decrypt_failed',
        ),
      );
      expect(notifications, 1);
      expect(operations, <String>['read']);
    } finally {
      service.dispose();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    }
  });

  test('stored sign-in can retry after persistence recovers', () async {
    FlutterSecureStorage.setMockInitialValues(<String, String>{});
    bool diskUnavailable = true;
    mockSecureStoragePersistence(
      persist: () async {
        if (diskUnavailable) {
          throw PlatformException(code: 'secure_storage_persistence_failed');
        }
      },
    );
    final FireflyService service = FireflyService();
    int notifications = 0;
    service.addListener(() => notifications++);
    try {
      expect(await service.signInFromStorage(), isFalse);
      expect(service.storageSignInException, isA<PlatformException>());
      diskUnavailable = false;
      expect(await service.signInFromStorage(), isFalse);
      expect(service.storageSignInException, isNull);
      expect(notifications, 2);
    } finally {
      service.dispose();
    }
  });

  test(
    'signing out removes credentials without orphaning encrypted databases',
    () async {
      FlutterSecureStorage.setMockInitialValues(<String, String>{
        'api_host': 'https://example.invalid',
        'api_key': 'synthetic-api-key',
        'api_headers': '{}',
        'notification_database_key': 'synthetic-database-key',
      });
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final FireflyService service = FireflyService();

      await service.signOut();

      expect(await service.storage.read(key: 'api_host'), isNull);
      expect(await service.storage.read(key: 'api_key'), isNull);
      expect(await service.storage.read(key: 'api_headers'), isNull);
      expect(
        await service.storage.read(key: 'notification_database_key'),
        'synthetic-database-key',
      );
    },
  );
}
