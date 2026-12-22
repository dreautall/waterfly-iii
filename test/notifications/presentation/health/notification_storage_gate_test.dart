import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:logging/logging.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:waterflyiii/generated/l10n/app_localizations.dart';
import 'package:waterflyiii/notifications/application/listeners/notification_listener_status.dart';
import 'package:waterflyiii/notifications/application/settings/notification_backup_file_gateway.dart';
import 'package:waterflyiii/notifications/notification_feature_scope.dart';
import 'package:waterflyiii/notifications/presentation/health/controllers/notification_storage_controller.dart';
import 'package:waterflyiii/notifications/presentation/health/notification_storage_gate.dart';
import 'package:waterflyiii/notifications/presentation/shared/notification_page_header.dart';

void main() {
  testWidgets(
    'a storage read failure on a mounted page replaces its navigation',
    (WidgetTester tester) async {
      final StateError storageFailure = StateError(
        'Database page could not be read',
      );
      final ValueNotifier<Object?> failure = ValueNotifier<Object?>(null);
      final NotificationStorageController controller =
          NotificationStorageController(
            probe: () async {},
            recover: (_) async {},
            isStorageFailure: (Object error) =>
                identical(error, storageFailure),
          );
      addTearDown(failure.dispose);
      await tester.pumpWidget(
        Provider<NotificationFeatureScope>.value(
          value: _Scope(controller),
          child: MaterialApp(
            localizationsDelegates: S.localizationsDelegates,
            supportedLocales: S.supportedLocales,
            home: ValueListenableBuilder<Object?>(
              valueListenable: failure,
              builder: (_, Object? error, _) => NotificationStorageGate(
                storageErrors: <Object?>[error],
                builder: (_) => const Text('feature navigation'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('feature navigation'), findsOneWidget);
      failure.value = StateError('Unrelated network failure');
      await tester.pumpAndSettle();
      expect(find.text('feature navigation'), findsOneWidget);
      failure.value = storageFailure;
      await tester.pumpAndSettle();
      expect(find.text('feature navigation'), findsNothing);
      expect(find.text('Notification setup unavailable'), findsOneWidget);
    },
  );

  testWidgets(
    'unreadable storage hides feature navigation and retry is nondestructive',
    (WidgetTester tester) async {
      int recoveries = 0;
      final NotificationStorageController controller =
          NotificationStorageController(
            probe: () async => throw StateError('unreadable database'),
            recover: (_) async => recoveries++,
          );
      await _show(tester, controller);

      expect(find.text('feature navigation'), findsNothing);
      expect(find.text('Notification setup unavailable'), findsOneWidget);
      expect(
        find.text('Background processor readiness is not confirmed'),
        findsOneWidget,
      );
      expect(find.text('Background processor is responding'), findsNothing);
      final Finder statusCard = find.ancestor(
        of: find.text('Notification access is enabled'),
        matching: find.byType(Card),
      );
      expect(
        find.descendant(of: statusCard, matching: find.byType(Divider)),
        findsNWidgets(2),
      );
      expect(
        find.ancestor(
          of: find.text(
            'Your Firefly III transactions and login are unaffected.',
          ),
          matching: find.byType(Card),
        ),
        findsOneWidget,
      );
      await tester.ensureVisible(find.text('Retry'));
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(find.text('Notification setup unavailable'), findsOneWidget);
      expect(recoveries, 0);
    },
  );

  testWidgets('cancel and invalid archives never start replacement', (
    WidgetTester tester,
  ) async {
    int recoveries = 0;
    final NotificationStorageController controller =
        NotificationStorageController(
          probe: () async => throw StateError('unreadable database'),
          recover: (_) async => recoveries++,
        );
    await _show(tester, controller);
    await tester.ensureVisible(find.text('Start fresh'));
    await tester.tap(find.text('Start fresh'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(recoveries, 0);

    await tester.ensureVisible(find.text('Restore configuration'));
    await tester.tap(find.text('Restore configuration'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Notification setup unavailable'), findsOneWidget);
    expect(recoveries, 0);
    expect(controller.error, isNotNull);
  });

  testWidgets('recovery uses the shared header and expandable diagnostics card', (
    WidgetTester tester,
  ) async {
    final StateError failure = StateError(
      'DatabaseException(open_failed /data/user/0/example/databases/notifications.db)',
    );
    final List<LogRecord> records = <LogRecord>[];
    final StreamSubscription<LogRecord> subscription = Logger(
      'Notifications.StorageAvailability',
    ).onRecord.listen(records.add);
    addTearDown(subscription.cancel);
    final NotificationStorageController controller =
        NotificationStorageController(
          probe: () async => throw failure,
          recover: (_) async {},
        );
    await _show(tester, controller);

    final NotificationPageHeader header = tester.widget(
      find.byType(NotificationPageHeader),
    );
    final ListView list = tester.widget(find.byType(ListView));
    expect(list.controller, same(header.scrollController));
    expect(
      tester.widget<Scaffold>(find.byType(Scaffold)).extendBodyBehindAppBar,
      isTrue,
    );
    final Finder details = find.text('Technical details');
    expect(
      find.ancestor(of: details, matching: find.byType(Card)),
      findsOneWidget,
    );
    expect(find.byType(SelectableText), findsNothing);
    await tester.ensureVisible(details);
    await tester.tap(details);
    await tester.pumpAndSettle();
    expect(
      find.text(
        'The notification database could not be opened.\n'
        'Error: database_open_failed',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('DatabaseException'), findsNothing);
    expect(find.textContaining('/data/user/0/'), findsNothing);
    expect(
      records.any((LogRecord record) => identical(record.error, failure)),
      isTrue,
    );
    expect(
      tester
          .widget<SelectableText>(find.byType(SelectableText))
          .style
          ?.fontFamily,
      'monospace',
    );
    await tester.ensureVisible(details);
    await tester.tap(details);
    await tester.pumpAndSettle();
    expect(find.byType(SelectableText), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

Future<void> _show(
  WidgetTester tester,
  NotificationStorageController controller,
) async {
  await tester.binding.setSurfaceSize(const Size(800, 1200));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    Provider<NotificationFeatureScope>.value(
      value: _Scope(controller),
      child: MaterialApp(
        localizationsDelegates: S.localizationsDelegates,
        supportedLocales: S.supportedLocales,
        home: NotificationStorageGate(
          builder: (_) => const Text('feature navigation'),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

class _Scope extends Fake implements NotificationFeatureScope {
  _Scope(this.storageController);
  @override
  final NotificationStorageController storageController;
  @override
  NotificationListenerStatusLoader get listenerStatusLoader => _StatusLoader();
  @override
  NotificationBackupFileGateway get backupFileGateway => _InvalidArchive();
}

class _StatusLoader implements NotificationListenerStatusLoader {
  @override
  Future<NotificationListenerStatus> load() async =>
      const NotificationListenerStatus(true, true, true);
}

class _InvalidArchive extends Fake implements NotificationBackupFileGateway {
  @override
  Future<Uint8List?> pickArchive() async => Uint8List.fromList(<int>[1, 2, 3]);
}
