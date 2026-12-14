import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:waterflyiii/generated/l10n/app_localizations.dart';
import 'package:waterflyiii/notifications/application/definitions/save_notification_definition.dart';
import 'package:waterflyiii/notifications/application/history/recent_notification_history.dart';
import 'package:waterflyiii/notifications/application/listeners/notification_access_settings_launcher.dart';
import 'package:waterflyiii/notifications/application/listeners/notification_listener_status.dart';
import 'package:waterflyiii/notifications/application/listeners/notification_listener_health_service.dart';
import 'package:waterflyiii/notifications/application/rules/notification_rule_operations.dart';
import 'package:waterflyiii/notifications/application/resources/notification_currency_catalogue.dart';
import 'package:waterflyiii/notifications/application/settings/notification_processing_settings.dart';
import 'package:waterflyiii/notifications/application/stores/notification_history_store.dart';
import 'package:waterflyiii/notifications/domain/actions/notification_action.dart';
import 'package:waterflyiii/notifications/domain/alerts/notification_alert.dart';
import 'package:waterflyiii/notifications/domain/conditions/notification_condition.dart';
import 'package:waterflyiii/notifications/domain/definitions/notification_definition.dart';
import 'package:waterflyiii/notifications/domain/definitions/notification_context.dart';
import 'package:waterflyiii/notifications/domain/extractors/reg_exp_definition.dart';
import 'package:waterflyiii/notifications/domain/history/notification_history_entry.dart';
import 'package:waterflyiii/notifications/domain/listeners/notification_listener_health_issue.dart';
import 'package:waterflyiii/notifications/domain/planning/transaction_creation_mode.dart';
import 'package:waterflyiii/notifications/domain/rules/notification_rule.dart';
import 'package:waterflyiii/notifications/notification_feature_scope.dart';
import 'package:waterflyiii/notifications/presentation/alerts/controllers/notification_alerts_view_model.dart';
import 'package:waterflyiii/notifications/presentation/definitions/controllers/notification_definitions_view_model.dart';
import 'package:waterflyiii/notifications/presentation/definitions/pages/notification_definitions_page.dart';
import 'package:waterflyiii/notifications/presentation/definitions/pages/notification_definition_details_page.dart';
import 'package:waterflyiii/notifications/presentation/history/controllers/recent_notifications_view_model.dart';
import 'package:waterflyiii/notifications/presentation/health/controllers/notification_listener_health_view_model.dart';
import 'package:waterflyiii/notifications/presentation/navigation/notification_navigation_coordinator.dart';
import 'package:waterflyiii/notifications/presentation/navigation/notification_page_menu.dart';
import 'package:waterflyiii/notifications/presentation/rules/pages/notification_rule_details_page.dart';
import '../support/in_memory_notification_stores.dart';
import '../../support/fake_notification_currency_catalogue.dart';

class _HistoryStore implements NotificationHistoryStore {
  _HistoryStore(this.entries);
  final List<NotificationHistoryEntry> entries;

  @override
  Future<bool> linkTransaction(
    String historyEntryId,
    String transactionId,
  ) async => false;

  @override
  Future<List<NotificationHistoryEntry>> load() async => entries;
  @override
  Future<void> record(NotificationHistoryEntry entry) async {}
  @override
  Future<void> clearAll() async {}
  @override
  Future<void> clearForApplication(String applicationId) async {}
}

class _SettingsStore implements NotificationProcessingSettingsStore {
  @override
  Future<NotificationProcessingSettings> load() async =>
      NotificationProcessingSettings.defaults;
  @override
  Future<void> save(NotificationProcessingSettings settings) async {}
  @override
  Future<void> reset() async {}
}

class _DelayedDefinitionStore extends InMemoryNotificationDefinitionStore {
  _DelayedDefinitionStore(super.definitions);

  final Completer<List<NotificationDefinition>> firstLoad =
      Completer<List<NotificationDefinition>>();
  bool _hasLoaded = false;

  @override
  Future<List<NotificationDefinition>> load() {
    if (_hasLoaded) return super.load();
    _hasLoaded = true;
    return firstLoad.future;
  }
}

void main() {
  for (final bool fromAlert in <bool>[true, false]) {
    testWidgets(
      'cold ${fromAlert ? "alert" : "history"} editor uses persisted currencies for new presets',
      (WidgetTester tester) async {
        final FakeCurrencyCatalogueGateway gateway =
            FakeCurrencyCatalogueGateway()..failure = StateError('offline');
        final FakeCurrencyCatalogueStore currencyStore =
            FakeCurrencyCatalogueStore();
        currencyStore.snapshots[gateway.connection] =
            NotificationCurrencySnapshot(
              updatedAt: DateTime.utc(2026, 12, 14),
              currencies: gateway.currencies,
            );
        final NotificationCurrencyCatalogue catalogue =
            NotificationCurrencyCatalogue(
              gateway: gateway,
              store: currencyStore,
            );
        addTearDown(catalogue.dispose);
        const NotificationDefinition definition = NotificationDefinition(
          id: 'bank',
          applicationId: 'com.example.bank',
          name: 'Example Bank',
          sampleTitle: 'Card payment',
          sampleBody: 'Paid RM 12.50',
          extractors: <RegExpDefinition>[],
          rules: <NotificationRule>[],
        );
        final InMemoryNotificationDefinitionStore definitions =
            InMemoryNotificationDefinitionStore(<NotificationDefinition>[
              definition,
            ]);
        final InMemoryNotificationAlertStore alerts =
            InMemoryNotificationAlertStore();
        final _HistoryStore history = _HistoryStore(
          <NotificationHistoryEntry>[],
        );
        final InMemoryNotificationListenerHealthStore health =
            InMemoryNotificationListenerHealthStore();
        final NotificationRuleOperations rules = NotificationRuleOperations(
          definitions,
        );
        final NotificationFeatureScope scope = NotificationFeatureScope(
          currencyCatalogue: catalogue,
          definitionStore: definitions,
          alertStore: alerts,
          historyStore: history,
          settingsStore: _SettingsStore(),
          definitionsViewModel: NotificationDefinitionsViewModel(
            definitions,
            SaveNotificationDefinition(definitions),
          ),
          recentNotificationsViewModel: RecentNotificationsViewModel(
            RecentNotificationHistory(
              definitions,
              alerts,
              historyStore: history,
            ),
          ),
          alertsViewModel: NotificationAlertsViewModel(alerts),
          healthViewModel: NotificationListenerHealthViewModel(
            store: health,
            service: NotificationListenerHealthService(
              store: health,
              definitionStore: definitions,
            ),
          ),
          ruleOperations: rules,
          listenerStatusLoader:
              const UnavailableNotificationListenerStatusLoader(),
          accessSettingsLauncher:
              const UnavailableNotificationAccessSettingsLauncher(),
        );
        addTearDown(scope.definitionsViewModel.dispose);
        addTearDown(scope.recentNotificationsViewModel.dispose);
        addTearDown(scope.alertsViewModel.dispose);
        addTearDown(scope.healthViewModel.dispose);
        final NotificationNavigationCoordinator coordinator =
            NotificationNavigationCoordinator(
              alertStore: alerts,
              definitionStore: definitions,
              ruleOperations: rules,
              scope: scope,
            );
        late BuildContext context;
        await tester.pumpWidget(
          Provider<NotificationFeatureScope>.value(
            value: scope,
            child: MaterialApp(
              localizationsDelegates: S.localizationsDelegates,
              supportedLocales: S.supportedLocales,
              home: Builder(
                builder: (BuildContext value) {
                  context = value;
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
        );
        expect(catalogue.snapshot, isNull);
        final Future<void> navigation = fromAlert
            ? coordinator.openDefinitionFromAlert(
                context,
                NotificationAlert.failure(
                  kind: NotificationAlertKind.evaluationFailed,
                  operation: 'Evaluating notification definition',
                  message: 'Review setup',
                  definitionId: definition.id,
                  applicationId: definition.applicationId,
                ),
              )
            : coordinator.openDefinitionFromNotification(
                context,
                RecentNotificationHistoryEntry(
                  definition: definition,
                  notification: NotificationHistoryEntry(
                    id: 'delivery',
                    applicationId: definition.applicationId,
                    title: 'Card payment',
                    body: 'Paid RM 12.50',
                    receivedAt: DateTime(2026, 12, 14),
                  ),
                ),
              );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Basic'));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Save definition'));
        await tester.pumpAndSettle();

        final NotificationDefinition saved = definitions.definitions.single;
        expect(saved.extractorMode, NotificationExtractorMode.basic);
        final RegExpDefinition amount = saved.extractors.firstWhere(
          (RegExpDefinition extractor) =>
              extractor.predefinedType == PredefinedRegExpDefinition.amount,
        );
        expect(
          amount
              .evaluate(
                NotificationContext(
                  title: 'Card payment',
                  body: 'Paid RM 12.50',
                  receivedAt: DateTime(2026, 12, 14),
                ),
              )
              .namedCaptures['amount'],
          <String>['12.50'],
        );
        expect(gateway.fetchCount, 0);

        Navigator.of(context).pop();
        await tester.pumpAndSettle();
        await navigation;
      },
    );
  }

  testWidgets('coordinator opens a rule draft with history context', (
    WidgetTester tester,
  ) async {
    final InMemoryNotificationDefinitionStore definitions =
        InMemoryNotificationDefinitionStore();
    final InMemoryNotificationAlertStore alerts =
        InMemoryNotificationAlertStore();
    final NotificationNavigationCoordinator coordinator =
        NotificationNavigationCoordinator(
          alertStore: alerts,
          definitionStore: definitions,
          ruleOperations: NotificationRuleOperations(definitions),
        );
    const NotificationDefinition definition = NotificationDefinition(
      id: 'bank',
      applicationId: 'com.example.bank',
      name: 'Example Bank',
      extractors: <RegExpDefinition>[],
      rules: <NotificationRule>[],
    );
    final RecentNotificationHistoryEntry entry = RecentNotificationHistoryEntry(
      notification: NotificationHistoryEntry(
        id: 'delivery',
        applicationId: 'com.example.bank',
        title: 'Card payment',
        body: 'Paid 12 CAD',
        receivedAt: DateTime(2026, 9, 26),
      ),
      definition: definition,
    );
    late BuildContext context;

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: S.localizationsDelegates,
        supportedLocales: S.supportedLocales,
        home: Builder(
          builder: (BuildContext value) {
            context = value;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    final Future<bool> result = coordinator.createRuleFromNotification(
      context,
      entry,
    );
    await tester.pumpAndSettle();

    final NotificationRuleDetailsPage page = tester.widget(
      find.byType(NotificationRuleDetailsPage),
    );
    expect(page.notificationContext.applicationId, 'com.example.bank');
    expect(page.notificationContext.applicationName, 'Example Bank');
    expect(page.notificationContext.deliveryId, 'delivery');
    expect(page.notificationContext.title, 'Card payment');
    expect(page.notificationContext.body, 'Paid 12 CAD');

    Navigator.of(context).pop();
    await tester.pumpAndSettle();
    expect(await result, isFalse);
  });

  testWidgets('coordinator locks history rule editing in test mode', (
    WidgetTester tester,
  ) async {
    final InMemoryNotificationDefinitionStore definitions =
        InMemoryNotificationDefinitionStore();
    final InMemoryNotificationAlertStore alerts =
        InMemoryNotificationAlertStore();
    final NotificationNavigationCoordinator coordinator =
        NotificationNavigationCoordinator(
          alertStore: alerts,
          definitionStore: definitions,
          ruleOperations: NotificationRuleOperations(definitions),
        );
    const NotificationRule rule = NotificationRule(
      id: 'payment-rule',
      name: 'Payments',
      conditions: <NotificationCondition>[],
      actions: <NotificationAction>[],
    );
    const NotificationDefinition definition = NotificationDefinition(
      id: 'bank',
      applicationId: 'com.example.bank',
      name: 'Example Bank',
      extractors: <RegExpDefinition>[],
      rules: <NotificationRule>[rule],
    );
    final RecentNotificationHistoryEntry entry = RecentNotificationHistoryEntry(
      notification: NotificationHistoryEntry(
        id: 'delivery',
        applicationId: 'com.example.bank',
        title: 'Card payment',
        body: 'Paid 12 CAD',
        receivedAt: DateTime(2026, 9, 26),
      ),
      definition: definition,
      matchingRule: rule,
    );
    late BuildContext context;

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: S.localizationsDelegates,
        supportedLocales: S.supportedLocales,
        home: Builder(
          builder: (BuildContext value) {
            context = value;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    final Future<bool> result = coordinator.editRuleFromNotification(
      context,
      entry,
    );
    await tester.pumpAndSettle();

    final NotificationRuleDetailsPage page = tester.widget(
      find.byType(NotificationRuleDetailsPage),
    );
    expect(page.initialTestMode, isTrue);
    expect(page.isTestModeLocked, isTrue);
    expect(page.isHistoryTestMode, isTrue);
    expect(page.notificationContext.title, 'Card payment');
    expect(page.notificationContext.body, 'Paid 12 CAD');

    Navigator.of(context).pop();
    await tester.pumpAndSettle();
    expect(await result, isFalse);
  });

  testWidgets('shows an active processing badge without blocking the menu', (
    WidgetTester tester,
  ) async {
    final InMemoryNotificationDefinitionStore definitions =
        InMemoryNotificationDefinitionStore();
    final InMemoryNotificationAlertStore alerts =
        InMemoryNotificationAlertStore();
    final _HistoryStore history = _HistoryStore(<NotificationHistoryEntry>[]);
    final InMemoryNotificationListenerHealthStore health =
        InMemoryNotificationListenerHealthStore(
          NotificationListenerHealthIssue(
            firstOccurredAt: DateTime.utc(2026, 10, 1),
            lastOccurredAt: DateTime.utc(2026, 10, 1),
            occurrenceCount: 1,
          ),
        );
    final NotificationRuleOperations rules = NotificationRuleOperations(
      definitions,
    );
    final NotificationFeatureScope scope = NotificationFeatureScope(
      definitionStore: definitions,
      alertStore: alerts,
      historyStore: history,
      settingsStore: _SettingsStore(),
      definitionsViewModel: NotificationDefinitionsViewModel(
        definitions,
        SaveNotificationDefinition(definitions),
      ),
      recentNotificationsViewModel: RecentNotificationsViewModel(
        RecentNotificationHistory(definitions, alerts, historyStore: history),
      ),
      alertsViewModel: NotificationAlertsViewModel(alerts),
      healthViewModel: NotificationListenerHealthViewModel(
        store: health,
        service: NotificationListenerHealthService(
          store: health,
          definitionStore: definitions,
        ),
      ),
      ruleOperations: rules,
      listenerStatusLoader: const UnavailableNotificationListenerStatusLoader(),
      accessSettingsLauncher:
          const UnavailableNotificationAccessSettingsLauncher(),
    );

    await tester.pumpWidget(
      Provider<NotificationFeatureScope>.value(
        value: scope,
        child: const MaterialApp(
          localizationsDelegates: S.localizationsDelegates,
          supportedLocales: S.supportedLocales,
          home: NotificationDefinitionsPage(showAppBar: true),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('!'), findsOneWidget);
    await tester.tap(find.byTooltip('Notification options'));
    await tester.pumpAndSettle();
    expect(find.text('Alerts'), findsOneWidget);
  });

  testWidgets('loads the alert badge through the alerts ViewModel', (
    WidgetTester tester,
  ) async {
    final NotificationAlert alert = NotificationAlert.failure(
      kind: NotificationAlertKind.evaluationFailed,
      operation: 'evaluate',
      message: 'failed',
    );

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: S.localizationsDelegates,
        supportedLocales: S.supportedLocales,
        home: Scaffold(
          body: NotificationPageMenu(
            alertStore: InMemoryNotificationAlertStore(<NotificationAlert>[
              alert,
            ]),
            definitionStore: InMemoryNotificationDefinitionStore(),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('1'), findsOneWidget);
  });

  testWidgets('refreshes the alert badge after a definition editor closes', (
    WidgetTester tester,
  ) async {
    const NotificationDefinition definition = NotificationDefinition(
      id: 'bank',
      applicationId: 'com.example.bank',
      name: 'Example Bank',
      extractors: <RegExpDefinition>[],
      rules: <NotificationRule>[],
      requiresMigrationReview: true,
      migrationReviewIssues: <NotificationMigrationIssue>{
        NotificationMigrationIssue.missingSettings,
      },
    );
    final NotificationAlert alert = NotificationAlert.failure(
      kind: NotificationAlertKind.migrationNeedsReview,
      operation: 'Review migration',
      message: 'Complete the imported setup.',
      applicationId: definition.applicationId,
      definitionId: definition.id,
      migrationIssue: NotificationMigrationIssue.missingSettings,
    );
    final InMemoryNotificationDefinitionStore definitions =
        InMemoryNotificationDefinitionStore(<NotificationDefinition>[
          definition,
        ]);
    final InMemoryNotificationAlertStore alerts =
        InMemoryNotificationAlertStore(<NotificationAlert>[alert]);
    final _HistoryStore history = _HistoryStore(<NotificationHistoryEntry>[]);
    final InMemoryNotificationListenerHealthStore health =
        InMemoryNotificationListenerHealthStore();
    final NotificationRuleOperations rules = NotificationRuleOperations(
      definitions,
    );
    final NotificationAlertsViewModel alertsViewModel =
        NotificationAlertsViewModel(alerts);
    final NotificationFeatureScope scope = NotificationFeatureScope(
      definitionStore: definitions,
      alertStore: alerts,
      historyStore: history,
      settingsStore: _SettingsStore(),
      definitionsViewModel: NotificationDefinitionsViewModel(
        definitions,
        SaveNotificationDefinition(definitions, alertStore: alerts),
        alertStore: alerts,
      ),
      recentNotificationsViewModel: RecentNotificationsViewModel(
        RecentNotificationHistory(definitions, alerts, historyStore: history),
      ),
      alertsViewModel: alertsViewModel,
      healthViewModel: NotificationListenerHealthViewModel(
        store: health,
        service: NotificationListenerHealthService(
          store: health,
          definitionStore: definitions,
        ),
      ),
      ruleOperations: rules,
      listenerStatusLoader: const UnavailableNotificationListenerStatusLoader(),
      accessSettingsLauncher:
          const UnavailableNotificationAccessSettingsLauncher(),
    );

    await tester.pumpWidget(
      Provider<NotificationFeatureScope>.value(
        value: scope,
        child: const MaterialApp(
          localizationsDelegates: S.localizationsDelegates,
          supportedLocales: S.supportedLocales,
          home: NotificationDefinitionsPage(showAppBar: true),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('1'), findsOneWidget);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Example Bank'));
    await tester.pumpAndSettle();
    expect(find.byType(NotificationDefinitionDetailsPage), findsOneWidget);

    await alerts.dismiss(alert.fingerprint);
    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(alertsViewModel.visibleAlerts, isEmpty);
    expect(find.text('1'), findsNothing);
  });

  testWidgets('refreshes the alert badge after foreground reconciliation', (
    WidgetTester tester,
  ) async {
    const NotificationDefinition definition = NotificationDefinition(
      id: 'bank',
      applicationId: 'com.example.bank',
      name: 'Example Bank',
      extractors: <RegExpDefinition>[],
      rules: <NotificationRule>[],
    );
    final NotificationAlert staleAlert = NotificationAlert.failure(
      kind: NotificationAlertKind.migrationNeedsReview,
      operation: 'Review migration',
      message: 'Enter a sample notification.',
      applicationId: definition.applicationId,
      definitionId: definition.id,
      migrationIssue: NotificationMigrationIssue.sampleMissing,
    );
    final _DelayedDefinitionStore definitions = _DelayedDefinitionStore(
      <NotificationDefinition>[definition],
    );
    final InMemoryNotificationAlertStore alerts =
        InMemoryNotificationAlertStore(<NotificationAlert>[staleAlert]);
    final _HistoryStore history = _HistoryStore(<NotificationHistoryEntry>[]);
    final InMemoryNotificationListenerHealthStore health =
        InMemoryNotificationListenerHealthStore();
    final NotificationRuleOperations rules = NotificationRuleOperations(
      definitions,
    );
    final NotificationAlertsViewModel alertsViewModel =
        NotificationAlertsViewModel(alerts);
    final NotificationFeatureScope scope = NotificationFeatureScope(
      definitionStore: definitions,
      alertStore: alerts,
      historyStore: history,
      settingsStore: _SettingsStore(),
      definitionsViewModel: NotificationDefinitionsViewModel(
        definitions,
        SaveNotificationDefinition(definitions, alertStore: alerts),
        alertStore: alerts,
      ),
      recentNotificationsViewModel: RecentNotificationsViewModel(
        RecentNotificationHistory(definitions, alerts, historyStore: history),
      ),
      alertsViewModel: alertsViewModel,
      healthViewModel: NotificationListenerHealthViewModel(
        store: health,
        service: NotificationListenerHealthService(
          store: health,
          definitionStore: definitions,
        ),
      ),
      ruleOperations: rules,
      listenerStatusLoader: const UnavailableNotificationListenerStatusLoader(),
      accessSettingsLauncher:
          const UnavailableNotificationAccessSettingsLauncher(),
    );

    await tester.pumpWidget(
      Provider<NotificationFeatureScope>.value(
        value: scope,
        child: const MaterialApp(
          localizationsDelegates: S.localizationsDelegates,
          supportedLocales: S.supportedLocales,
          home: NotificationDefinitionsPage(showAppBar: true),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('1'), findsOneWidget);

    definitions.firstLoad.complete(<NotificationDefinition>[definition]);
    await tester.pumpAndSettle();

    expect(alerts.alerts, isEmpty);
    expect(alertsViewModel.visibleAlerts, isEmpty);
    expect(find.text('1'), findsNothing);
  });

  testWidgets('notifies the parent after the alerts page closes', (
    WidgetTester tester,
  ) async {
    int closeCount = 0;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: S.localizationsDelegates,
        supportedLocales: S.supportedLocales,
        home: Scaffold(
          body: NotificationPageMenu(
            alertStore: InMemoryNotificationAlertStore(),
            definitionStore: InMemoryNotificationDefinitionStore(),
            onPageClosed: () async {
              closeCount++;
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Notification options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Alerts'));
    await tester.pumpAndSettle();
    expect(find.text('Notification alerts'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(closeCount, 1);
  });

  testWidgets('opens and saves the definition from recent notifications', (
    WidgetTester tester,
  ) async {
    final InMemoryNotificationDefinitionStore definitions =
        InMemoryNotificationDefinitionStore(<NotificationDefinition>[
          const NotificationDefinition(
            id: 'bank',
            applicationId: 'com.example.bank',
            name: 'Example Bank',
            sampleTitle: 'Payment',
            sampleBody: 'Paid 12 CAD',
            extractors: <RegExpDefinition>[],
            rules: <NotificationRule>[],
            extractorMode: NotificationExtractorMode.advanced,
          ),
        ]);
    final InMemoryNotificationAlertStore alerts =
        InMemoryNotificationAlertStore();
    final _HistoryStore history = _HistoryStore(<NotificationHistoryEntry>[
      NotificationHistoryEntry(
        id: 'payment',
        applicationId: 'com.example.bank',
        title: 'Card payment',
        body: 'Paid 12 CAD',
        receivedAt: DateTime(2026, 9, 26),
      ),
    ]);
    final NotificationRuleOperations rules = NotificationRuleOperations(
      definitions,
    );
    final InMemoryNotificationListenerHealthStore health =
        InMemoryNotificationListenerHealthStore();
    final NotificationFeatureScope scope = NotificationFeatureScope(
      definitionStore: definitions,
      alertStore: alerts,
      historyStore: history,
      settingsStore: _SettingsStore(),
      definitionsViewModel: NotificationDefinitionsViewModel(
        definitions,
        SaveNotificationDefinition(definitions),
      ),
      recentNotificationsViewModel: RecentNotificationsViewModel(
        RecentNotificationHistory(definitions, alerts, historyStore: history),
      ),
      alertsViewModel: NotificationAlertsViewModel(
        alerts,
        definitionStore: definitions,
        ruleOperations: rules,
      ),
      healthViewModel: NotificationListenerHealthViewModel(
        store: health,
        service: NotificationListenerHealthService(
          store: health,
          definitionStore: definitions,
        ),
      ),
      ruleOperations: rules,
      listenerStatusLoader: const UnavailableNotificationListenerStatusLoader(),
      accessSettingsLauncher:
          const UnavailableNotificationAccessSettingsLauncher(),
    );
    await tester.pumpWidget(
      Provider<NotificationFeatureScope>.value(
        value: scope,
        child: const MaterialApp(
          localizationsDelegates: S.localizationsDelegates,
          supportedLocales: S.supportedLocales,
          home: Scaffold(body: NotificationPageMenu()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Notification options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Recent notifications'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Card payment'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.arrow_drop_down), findsNothing);
    await tester.tap(
      find.byKey(const Key('single-recent-notification-action')),
    );
    await tester.pumpAndSettle();

    expect(find.byType(NotificationDefinitionDetailsPage), findsOneWidget);
    expect(find.text('Example Bank'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Create transaction automatically'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -100));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create transaction automatically'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Save definition'));
    await tester.pumpAndSettle();
    expect(
      definitions.definitions.single.transactionCreationMode,
      TransactionCreationMode.automatic,
    );
  });
}
