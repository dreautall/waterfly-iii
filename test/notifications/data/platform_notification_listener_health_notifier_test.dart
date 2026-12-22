import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:waterflyiii/notifications/data/listeners/platform_notification_listener_health_notifier.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const MethodChannel channel = MethodChannel(
    'dexterous.com/flutter/local_notifications',
  );
  const PlatformNotificationListenerHealthNotifier notifier =
      PlatformNotificationListenerHealthNotifier();
  late List<MethodCall> calls;

  setUp(() {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    calls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall call) async {
          calls.add(call);
          return null;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    debugDefaultTargetPlatformOverride = null;
  });

  test(
    'updates the visible paused notification without repeating alerts',
    () async {
      await notifier.showActive(1);
      await notifier.showActive(204);

      expect(calls.map((MethodCall call) => call.method), <String>[
        'show',
        'show',
      ]);
      final Map<Object?, Object?> first = calls.first.arguments;
      final Map<Object?, Object?> update = calls.last.arguments;
      expect(update['id'], first['id']);
      expect(first['body'], contains('One notification was skipped.'));
      expect(update['body'], contains('204 notifications were skipped.'));
      for (final Map<Object?, Object?> arguments in <Map<Object?, Object?>>[
        first,
        update,
      ]) {
        final Map<Object?, Object?> details =
            arguments['platformSpecifics']! as Map<Object?, Object?>;
        expect(details['onlyAlertOnce'], isTrue);
        expect(details['playSound'], isTrue);
        expect(details['enableVibration'], isTrue);
        expect(details['silent'], isFalse);
      }
    },
  );

  test('recovery clears the alert before a later incident is posted', () async {
    await notifier.showActive(3);
    await notifier.clearActive();
    await notifier.showActive(1);

    expect(calls.map((MethodCall call) => call.method), <String>[
      'show',
      'cancel',
      'show',
    ]);
    final Map<Object?, Object?> first = calls.first.arguments;
    final Map<Object?, Object?> cancellation = calls[1].arguments;
    final Map<Object?, Object?> nextIncident = calls.last.arguments;
    expect(cancellation['id'], first['id']);
    expect(nextIncident['id'], first['id']);
    final Map<Object?, Object?> details =
        nextIncident['platformSpecifics']! as Map<Object?, Object?>;
    expect(details['onlyAlertOnce'], isTrue);
    expect(details['playSound'], isTrue);
    expect(details['enableVibration'], isTrue);
  });
}
