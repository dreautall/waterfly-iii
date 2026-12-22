import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:waterflyiii/notifications/application/settings/notification_processing_configuration_service.dart';
import 'package:waterflyiii/notifications/presentation/health/controllers/notification_storage_controller.dart';

void main() {
  test('unavailable storage can retry without invoking recovery', () async {
    bool unavailable = true;
    int recoveries = 0;
    final StateError failure = StateError('Unreadable database');
    final NotificationStorageController controller =
        NotificationStorageController(
          probe: () async {
            if (unavailable) throw failure;
          },
          recover: (NotificationProcessingBackup? _) async {
            recoveries++;
          },
        );
    addTearDown(controller.dispose);
    await controller.check();
    expect(controller.checked, isTrue);
    expect(controller.error, same(failure));
    unavailable = false;
    await controller.check();
    expect(controller.error, isNull);
    expect(controller.busy, isFalse);
    expect(recoveries, 0);
  });

  test(
    'failed replacement stays on recovery instead of exposing pages',
    () async {
      int probes = 0;
      final StateError failure = StateError('Disk unavailable');
      final NotificationStorageController controller =
          NotificationStorageController(
            probe: () async {
              probes++;
            },
            recover: (NotificationProcessingBackup? _) async => throw failure,
          );
      addTearDown(controller.dispose);
      await controller.recover(null);
      expect(controller.error, same(failure));
      expect(controller.busy, isFalse);
      expect(probes, 0);
    },
  );

  test(
    'a later storage failure is not cleared by an older successful probe',
    () async {
      final Completer<void> probe = Completer<void>();
      final StateError storageFailure = StateError('Storage read failed');
      final NotificationStorageController controller =
          NotificationStorageController(
            probe: () => probe.future,
            recover: (_) async {},
            isStorageFailure: (Object error) =>
                identical(error, storageFailure),
          );
      addTearDown(controller.dispose);
      final Future<void> check = controller.check();
      controller.reportFailure(StateError('Unrelated network failure'));
      expect(controller.error, isNull);
      controller.reportFailure(storageFailure);
      probe.complete();
      await check;
      expect(controller.error, same(storageFailure));
    },
  );
}
