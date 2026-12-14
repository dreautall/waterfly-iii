import 'package:flutter_test/flutter_test.dart';
import 'package:waterflyiii/notifications/application/processing/notification_definition_processor.dart';
import 'package:waterflyiii/notifications/application/listeners/notification_listener_orchestrator.dart';
import 'package:waterflyiii/notifications/application/resources/notification_currency_catalogue.dart';
import 'package:waterflyiii/notifications/application/stores/notification_alert_store.dart';
import 'package:waterflyiii/notifications/application/stores/notification_definition_store.dart';
import 'package:waterflyiii/notifications/data/repositories/notification_definition_repository.dart';
import 'package:waterflyiii/notifications/data/repositories/notification_definition_storage.dart';
import 'package:waterflyiii/notifications/domain/actions/notification_action.dart';
import 'package:waterflyiii/notifications/domain/actions/set_transaction_field_action.dart';
import 'package:waterflyiii/notifications/domain/alerts/notification_alert.dart';
import 'package:waterflyiii/notifications/domain/conditions/notification_condition.dart';
import 'package:waterflyiii/notifications/domain/conditions/value_exists_condition.dart';
import 'package:waterflyiii/notifications/domain/conditions/values_equal_condition.dart';
import 'package:waterflyiii/notifications/domain/conditions/any_condition.dart';
import 'package:waterflyiii/notifications/domain/conditions/not_condition.dart';
import 'package:waterflyiii/notifications/domain/conditions/values_greater_than_condition.dart';
import 'package:waterflyiii/notifications/domain/definitions/notification_context.dart';
import 'package:waterflyiii/notifications/domain/definitions/notification_definition.dart';
import 'package:waterflyiii/notifications/domain/extractors/reg_exp_definition.dart';
import 'package:waterflyiii/notifications/domain/rules/notification_rule.dart';
import 'package:waterflyiii/notifications/domain/rules/notification_action_group.dart';
import 'package:waterflyiii/notifications/domain/rules/notification_rule_processing_mode.dart';
import 'package:waterflyiii/notifications/domain/history/notification_processing_outcome.dart';
import 'package:waterflyiii/notifications/domain/transactions/transaction_field.dart';
import 'package:waterflyiii/notifications/domain/value_sources/literal_value_source.dart';
import 'package:waterflyiii/notifications/domain/value_sources/notification_property_value_source.dart';
import 'package:waterflyiii/notifications/domain/value_sources/reg_exp_capture_value_source.dart';
import '../../support/fake_notification_currency_catalogue.dart';
import 'package:waterflyiii/notificationlistener.dart'
    show resolveNotificationDefinitionProcessing;

class InMemoryStorage implements NotificationDefinitionStorage {
  InMemoryStorage(this.data);

  Map<String, dynamic>? data;

  @override
  Future<Map<String, dynamic>?> read() async => data;

  @override
  Future<void> write(Map<String, dynamic> value) async {
    data = value;
  }

  @override
  Future<NotificationDefinitionInitializationResult> initializeIfAbsent(
    Map<String, dynamic> value,
  ) async {
    final Map<String, dynamic>? existing = data;
    if (existing != null) {
      return NotificationDefinitionInitializationResult(
        data: existing,
        initializedByCaller: false,
      );
    }
    data = value;
    return NotificationDefinitionInitializationResult(
      data: value,
      initializedByCaller: true,
    );
  }
}

class FailingNotificationDefinitionStore
    implements NotificationDefinitionStore {
  @override
  Future<List<NotificationDefinition>> load() =>
      Future<List<NotificationDefinition>>.error(
        const FormatException('Invalid definitions document'),
      );

  @override
  Future<void> save(List<NotificationDefinition> definitions) =>
      Future<void>.value();
}

class InMemoryAlertStore implements NotificationAlertStore {
  final List<NotificationAlert> alerts = <NotificationAlert>[];

  @override
  Future<void> clearForApplication(String applicationId) async {}

  @override
  Future<void> clearAll() async {
    alerts.clear();
  }

  @override
  Future<List<NotificationAlert>> load() async => alerts;

  @override
  Future<void> record(NotificationAlert alert) async {
    alerts.add(alert);
  }

  @override
  Future<void> dismiss(String fingerprint) async {}

  @override
  Future<void> restore(NotificationAlert alert) async {}
}

NotificationDefinition _mappedAmountDefinition(
  RegExpDefinition amount, {
  NotificationExtractorMode mode = NotificationExtractorMode.advanced,
}) => NotificationDefinition(
  id: 'bank',
  applicationId: 'bank',
  name: 'Bank',
  sampleTitle: 'Transfer',
  sampleBody: 'USD 1,000.00',
  extractorMode: mode,
  extractors: <RegExpDefinition>[amount],
  rules: <NotificationRule>[
    NotificationRule(
      id: 'rule',
      name: 'Transfer',
      conditions: const <NotificationCondition>[],
      isPredefined: mode == NotificationExtractorMode.basic,
      reviewedPredefinedFields: const <TransactionField>{
        TransactionField.amount,
      },
      actions: <NotificationAction>[
        SetTransactionFieldAction(
          target: TransactionField.amount,
          valueSource: RegExpCaptureValueSource(
            extractorId: amount.id,
            captureName: 'amount',
          ),
        ),
      ],
    ),
  ],
);

void main() {
  test(
    'unused catalogue failures do not bypass unrelated incomplete setup',
    () async {
      final RegExpDefinition unused =
          RegExpDefinition.createPredefinedRegExpDefinition(
            PredefinedRegExpDefinition.currency,
            currencyTokens: <String>[],
          );
      final RegExpDefinition custom =
          RegExpDefinition.createCustomRegExpDefinition(
            'Custom amount',
            r'amount=(?<amount>\d+)',
          );
      final NotificationDefinition mapped = _mappedAmountDefinition(custom);
      final NotificationDefinition definition = mapped.copyWith(
        extractors: <RegExpDefinition>[custom, unused],
        rules: <NotificationRule>[
          const NotificationRule(
            id: 'literal',
            name: 'Literal',
            conditions: <NotificationCondition>[],
            actions: <NotificationAction>[
              SetTransactionFieldAction(
                target: TransactionField.amount,
                valueSource: LiteralValueSource('12.50'),
              ),
            ],
          ),
          ...mapped.rules,
        ],
      );
      expect(definition.status, NotificationDefinitionStatus.needsSetup);
      final InMemoryAlertStore alerts = InMemoryAlertStore();
      expect(
        await NotificationDefinitionProcessor(
          NotificationDefinitionRepository(InMemoryStorage(null)),
          alertStore: alerts,
        ).process(
          NotificationContext(
            applicationId: 'bank',
            title: 'Transfer',
            body: 'Paid 12.50',
            receivedAt: DateTime(2026, 12, 11),
          ),
          definitions: <NotificationDefinition>[definition],
        ),
        isEmpty,
      );
      expect(alerts.alerts, isEmpty);
    },
  );

  test(
    'a rejected conditional group does not require its currency actions',
    () async {
      final RegExpDefinition amount =
          RegExpDefinition.createPredefinedRegExpDefinition(
            PredefinedRegExpDefinition.amount,
            currencyTokens: <String>[],
          );
      final NotificationDefinition mapped = _mappedAmountDefinition(amount);
      final NotificationDefinition definition = mapped.copyWith(
        rules: <NotificationRule>[
          NotificationRule(
            id: 'literal',
            name: 'Literal',
            conditions: const <NotificationCondition>[],
            actions: const <NotificationAction>[
              SetTransactionFieldAction(
                target: TransactionField.amount,
                valueSource: LiteralValueSource('12.50'),
              ),
            ],
            conditionalActionGroups: <NotificationActionGroup>[
              NotificationActionGroup(
                id: 'not-applicable',
                name: 'Not applicable',
                conditions: const <NotificationCondition>[
                  ValuesEqualCondition(
                    left: LiteralValueSource('actual'),
                    right: LiteralValueSource('different'),
                  ),
                ],
                actions: mapped.rules.single.actions,
              ),
            ],
          ),
        ],
      );
      final InMemoryAlertStore alerts = InMemoryAlertStore();
      final List<ProcessedNotificationDefinition> results =
          await NotificationDefinitionProcessor(
            NotificationDefinitionRepository(InMemoryStorage(null)),
            alertStore: alerts,
          ).process(
            NotificationContext(
              applicationId: 'bank',
              title: 'Transfer',
              body: 'Paid 12.50',
              receivedAt: DateTime(2026, 12, 11),
            ),
            definitions: <NotificationDefinition>[definition],
          );
      expect(results.single.evaluation.effectiveTransactionIntent, isNotNull);
      expect(alerts.alerts, isEmpty);
    },
  );

  for (final bool ignore in <bool>[false, true]) {
    test(
      'a reachable ${ignore ? 'ignore' : 'literal'} rule does not need later currencies',
      () async {
        final RegExpDefinition amount =
            RegExpDefinition.createPredefinedRegExpDefinition(
              PredefinedRegExpDefinition.amount,
              currencyTokens: <String>[],
            );
        final NotificationDefinition mapped = _mappedAmountDefinition(amount);
        final NotificationRule literal = NotificationRule(
          id: 'first',
          name: 'First',
          processingMode: ignore
              ? NotificationRuleProcessingMode.ignore
              : NotificationRuleProcessingMode.prompt,
          conditions: const <NotificationCondition>[],
          actions: const <NotificationAction>[
            SetTransactionFieldAction(
              target: TransactionField.amount,
              valueSource: LiteralValueSource('12.50'),
            ),
          ],
        );
        final NotificationDefinition definition = mapped.copyWith(
          sharedActions: ignore
              ? mapped.rules.single.actions
              : const <NotificationAction>[],
          rules: <NotificationRule>[
            mapped.rules.single.copyWith(
              id: 'rejected-before-first',
              conditions: const <NotificationCondition>[
                ValuesEqualCondition(
                  left: LiteralValueSource('actual'),
                  right: LiteralValueSource('different'),
                ),
              ],
            ),
            literal,
            ...mapped.rules,
          ],
        );
        final FakeCurrencyCatalogueGateway gateway =
            FakeCurrencyCatalogueGateway()..failure = StateError('offline');
        final NotificationCurrencyCatalogue catalogue =
            NotificationCurrencyCatalogue(
              gateway: gateway,
              store: FakeCurrencyCatalogueStore(),
            );
        addTearDown(catalogue.dispose);
        final InMemoryAlertStore alerts = InMemoryAlertStore();
        final List<ProcessedNotificationDefinition> results =
            await NotificationDefinitionProcessor(
              NotificationDefinitionRepository(InMemoryStorage(null)),
              currencyCatalogue: catalogue,
              alertStore: alerts,
            ).process(
              NotificationContext(
                applicationId: 'bank',
                title: 'Transfer',
                body: 'Paid 12.50',
                receivedAt: DateTime(2026, 12, 11),
              ),
              definitions: <NotificationDefinition>[definition],
            );
        expect(results.single.evaluation.selectedRuleId, 'first');
        expect(
          results.single.evaluation.effectiveTransactionIntent,
          ignore ? isNull : isNotNull,
        );
        expect(gateway.fetchCount, 0);
        expect(alerts.alerts, isEmpty);
      },
    );
  }

  test(
    'an unresolved earlier currency condition never falls through to a literal rule',
    () async {
      final RegExpDefinition currency =
          RegExpDefinition.createPredefinedRegExpDefinition(
            PredefinedRegExpDefinition.currency,
            currencyTokens: <String>[],
          );
      final RegExpCaptureValueSource capture = RegExpCaptureValueSource(
        extractorId: currency.id,
        captureName: 'preCurrency',
      );
      for (final NotificationCondition condition in <NotificationCondition>[
        ValueExistsCondition(capture),
        NotCondition(ValueExistsCondition(capture)),
        AnyCondition(<NotificationCondition>[
          const ValueExistsCondition(LiteralValueSource('')),
          ValueExistsCondition(capture),
        ]),
      ]) {
        final NotificationDefinition definition =
            _mappedAmountDefinition(currency).copyWith(
              rules: <NotificationRule>[
                NotificationRule(
                  id: 'uncertain',
                  name: 'Uncertain',
                  conditions: <NotificationCondition>[condition],
                  actions: const <NotificationAction>[],
                ),
                const NotificationRule(
                  id: 'fallback',
                  name: 'Fallback',
                  conditions: <NotificationCondition>[],
                  actions: <NotificationAction>[
                    SetTransactionFieldAction(
                      target: TransactionField.amount,
                      valueSource: LiteralValueSource('12.50'),
                    ),
                  ],
                ),
              ],
            );
        final InMemoryAlertStore alerts = InMemoryAlertStore();
        final List<ProcessedNotificationDefinition> results =
            await NotificationDefinitionProcessor(
              NotificationDefinitionRepository(InMemoryStorage(null)),
              alertStore: alerts,
            ).process(
              NotificationContext(
                applicationId: 'bank',
                title: 'Transfer',
                body: 'Paid 12.50',
                receivedAt: DateTime(2026, 12, 11),
              ),
              definitions: <NotificationDefinition>[definition],
            );
        expect(results, isEmpty);
        expect(
          alerts.alerts.single.kind,
          NotificationAlertKind.evaluationFailed,
        );
      }
    },
  );

  test(
    'a resolved alternative condition does not require the currency branch',
    () async {
      final RegExpDefinition currency =
          RegExpDefinition.createPredefinedRegExpDefinition(
            PredefinedRegExpDefinition.currency,
            currencyTokens: <String>[],
          );
      final NotificationDefinition definition =
          _mappedAmountDefinition(currency).copyWith(
            rules: <NotificationRule>[
              NotificationRule(
                id: 'alternative',
                name: 'Alternative',
                conditions: <NotificationCondition>[
                  AnyCondition(<NotificationCondition>[
                    ValueExistsCondition(
                      RegExpCaptureValueSource(
                        extractorId: currency.id,
                        captureName: 'preCurrency',
                      ),
                    ),
                    const ValueExistsCondition(LiteralValueSource('present')),
                  ]),
                ],
                actions: const <NotificationAction>[
                  SetTransactionFieldAction(
                    target: TransactionField.amount,
                    valueSource: LiteralValueSource('12.50'),
                  ),
                ],
              ),
            ],
          );
      final InMemoryAlertStore alerts = InMemoryAlertStore();
      final List<ProcessedNotificationDefinition> results =
          await NotificationDefinitionProcessor(
            NotificationDefinitionRepository(InMemoryStorage(null)),
            alertStore: alerts,
          ).process(
            NotificationContext(
              applicationId: 'bank',
              title: 'Transfer',
              body: 'Paid 12.50',
              receivedAt: DateTime(2026, 12, 11),
            ),
            definitions: <NotificationDefinition>[definition],
          );
      expect(results.single.evaluation.effectiveTransactionIntent, isNotNull);
      expect(alerts.alerts, isEmpty);
    },
  );

  for (final bool hasCatalogue in <bool>[true, false]) {
    test(
      'processor ${hasCatalogue ? 'recognizes ringgit from saved currencies' : 'reports missing currencies instead of silently ignoring amounts'}',
      () async {
        final RegExpDefinition amount =
            RegExpDefinition.createPredefinedRegExpDefinition(
              PredefinedRegExpDefinition.amount,
            );
        final NotificationDefinitionRepository repository =
            NotificationDefinitionRepository(
              InMemoryStorage(null),
              currencyTokensLoader: () async =>
                  hasCatalogue ? <String>['USD', 'MYR', 'RM'] : <String>[],
            );
        await repository.save(<NotificationDefinition>[
          _mappedAmountDefinition(amount),
        ]);
        final InMemoryAlertStore alerts = InMemoryAlertStore();
        final List<ProcessedNotificationDefinition> results =
            await NotificationDefinitionProcessor(
              repository,
              alertStore: alerts,
            ).process(
              NotificationContext(
                applicationId: 'bank',
                title: 'Transfer',
                body:
                    "You've transferred RM 1,000.00 to NAME of RECIPIENT's "
                    'eWALLET account ending ****1234. REF: 12345678',
                receivedAt: DateTime(2026, 12, 11),
              ),
            );
        if (hasCatalogue) {
          expect(
            results.single.evaluation.extractionResults[amount.id]!.capturesFor(
              'amount',
            ),
            <String>['1,000.00'],
          );
          expect(alerts.alerts, isEmpty);
        } else {
          expect(results, isEmpty);
          expect(
            alerts.alerts.single.kind,
            NotificationAlertKind.evaluationFailed,
          );
        }
      },
    );
  }

  for (final NotificationExtractorMode mode in <NotificationExtractorMode>[
    NotificationExtractorMode.basic,
    NotificationExtractorMode.advanced,
  ]) {
    test(
      'recovers currencies before checking $mode readiness on upgrade',
      () async {
        final RegExpDefinition amount =
            RegExpDefinition.createPredefinedRegExpDefinition(
              PredefinedRegExpDefinition.amount,
            );
        final NotificationCurrencyCatalogue catalogue =
            NotificationCurrencyCatalogue(
              gateway: FakeCurrencyCatalogueGateway(),
              store: FakeCurrencyCatalogueStore(),
            );
        addTearDown(catalogue.dispose);
        final NotificationDefinitionRepository repository =
            NotificationDefinitionRepository(
              InMemoryStorage(null),
              currencyTokensLoader: catalogue.readTokens,
            );
        final NotificationDefinition definition = _mappedAmountDefinition(
          amount,
          mode: mode,
        );
        expect(definition.status, NotificationDefinitionStatus.ready);
        await repository.save(<NotificationDefinition>[definition]);
        expect(
          (await repository.load()).single.status,
          isNot(NotificationDefinitionStatus.ready),
        );
        final InMemoryAlertStore alerts = InMemoryAlertStore();
        final List<ProcessedNotificationDefinition> results =
            await NotificationDefinitionProcessor(
              repository,
              alertStore: alerts,
              currencyCatalogue: catalogue,
            ).process(
              NotificationContext(
                applicationId: 'bank',
                body: 'RM 1,000.00',
                title: 'Transfer',
                receivedAt: DateTime(2026, 12, 11),
              ),
            );
        expect(results.single.evaluation.effectiveTransactionIntent, isNotNull);
        expect(alerts.alerts, isEmpty);
        expect(
          (await repository.load()).single.status,
          NotificationDefinitionStatus.ready,
        );
      },
    );
  }

  test(
    'failed recovery alerts mapped rules but preserves independent rules',
    () async {
      final RegExpDefinition amount =
          RegExpDefinition.createPredefinedRegExpDefinition(
            PredefinedRegExpDefinition.amount,
          );
      final RegExpDefinition currency =
          RegExpDefinition.createPredefinedRegExpDefinition(
            PredefinedRegExpDefinition.currency,
          );
      final RegExpDefinition custom =
          RegExpDefinition.createCustomRegExpDefinition(
            'Custom amount',
            r'(?<amount>\d+\.\d{2})',
          );
      final FakeCurrencyCatalogueGateway gateway =
          FakeCurrencyCatalogueGateway()..failure = StateError('offline');
      final FakeCurrencyCatalogueStore cache = FakeCurrencyCatalogueStore()
        ..loadFailure = const FormatException('Corrupt catalogue');
      final NotificationCurrencyCatalogue catalogue =
          NotificationCurrencyCatalogue(gateway: gateway, store: cache);
      addTearDown(catalogue.dispose);
      final NotificationDefinitionRepository repository =
          NotificationDefinitionRepository(
            InMemoryStorage(null),
            currencyTokensLoader: catalogue.readTokens,
          );
      await repository.save(<NotificationDefinition>[
        _mappedAmountDefinition(amount),
        _mappedAmountDefinition(custom).copyWith(
          id: 'independent',
          extractors: <RegExpDefinition>[custom, currency],
        ),
        _mappedAmountDefinition(
          amount,
        ).copyWith(id: 'different-app', applicationId: 'other.bank'),
      ]);
      final InMemoryAlertStore alerts = InMemoryAlertStore();
      final NotificationDefinitionProcessor processor =
          NotificationDefinitionProcessor(
            repository,
            alertStore: alerts,
            currencyCatalogue: catalogue,
          );
      final NotificationContext notification = NotificationContext(
        applicationId: 'bank',
        body: 'Paid 12.50',
        title: 'Transfer',
        receivedAt: DateTime(2026, 12, 11),
      );
      final List<ProcessedNotificationDefinition> results = await processor
          .process(notification);
      expect(results.single.definition.id, 'independent');
      expect(results.single.evaluation.effectiveTransactionIntent, isNotNull);
      expect(alerts.alerts.single.kind, NotificationAlertKind.evaluationFailed);
      expect(alerts.alerts.single.definitionId, 'bank');
      expect(gateway.fetchCount, 1);
      final List<NotificationDefinition> registered = await repository.load();
      final NotificationDefinitionProcessingResult processing =
          resolveNotificationDefinitionProcessing(
            notification: notification,
            registeredDefinitions: registered,
            processedDefinitions: results,
            failures: alerts.alerts,
          );
      expect(processing.intent, isNotNull);
      expect(
        processing.outcome.status,
        NotificationProcessingOutcomeStatus.matched,
      );
      for (final String? failedId in <String?>[null, 'independent']) {
        final NotificationDefinitionProcessingResult blocked =
            resolveNotificationDefinitionProcessing(
              notification: notification,
              registeredDefinitions: registered,
              processedDefinitions: results,
              failures: <NotificationAlert>[
                NotificationAlert.failure(
                  kind: NotificationAlertKind.evaluationFailed,
                  operation: 'Test failure',
                  message: 'Failure on the selected definition or delivery',
                  definitionId: failedId,
                  notification: notification,
                ),
              ],
            );
        expect(blocked.intent, isNull);
        expect(
          blocked.outcome.status,
          NotificationProcessingOutcomeStatus.failed,
        );
      }
      expect(
        (await processor.process(notification)).single.definition.id,
        'independent',
      );
      expect(gateway.fetchCount, 1);
    },
  );

  // Ensures notifications cannot be evaluated by definitions for another app.
  // This prevents one app's parsing configuration from leaking into another.
  test(
    'evaluates only definitions matching the notification application',
    () async {
      final InMemoryStorage storage = InMemoryStorage(null);
      final NotificationDefinitionRepository repository =
          NotificationDefinitionRepository(storage);
      await repository.save(<NotificationDefinition>[
        NotificationDefinition(
          id: 'matching',
          applicationId: 'com.example.bank',
          name: 'Example Bank',
          sampleTitle: 'Card payment',
          sampleBody: 'Paid 12.50 CAD',
          extractors: <RegExpDefinition>[
            RegExpDefinition.createPredefinedRegExpDefinition(
              PredefinedRegExpDefinition.notificationTitle,
            ),
          ],
          rules: <NotificationRule>[
            const NotificationRule(
              id: 'rule',
              name: 'Rule',
              conditions: <NotificationCondition>[],
              actions: <NotificationAction>[],
            ),
          ],
          extractorMode: NotificationExtractorMode.advanced,
        ),
        NotificationDefinition(
          id: 'other',
          applicationId: 'com.other.bank',
          name: 'Other Bank',
          extractors: <RegExpDefinition>[
            RegExpDefinition.createPredefinedRegExpDefinition(
              PredefinedRegExpDefinition.notificationTitle,
            ),
          ],
          rules: <NotificationRule>[],
        ),
      ]);

      final List<ProcessedNotificationDefinition> results =
          await NotificationDefinitionProcessor(repository).process(
            NotificationContext(
              applicationId: 'com.example.bank',
              title: 'Card payment',
              body: 'Paid 12.50 CAD',
              receivedAt: DateTime(2026, 8, 27),
            ),
          );

      expect(
        results.map(
          (ProcessedNotificationDefinition result) => result.definition.id,
        ),
        <String>['matching'],
      );
    },
  );

  test(
    'skips a Basic definition until its adjustable mappings are reviewed',
    () async {
      final RegExpDefinition amount =
          RegExpDefinition.createCustomRegExpDefinition(
            'Amounts',
            r'(?<amount>\d+)',
          );
      final InMemoryStorage storage = InMemoryStorage(null);
      final NotificationDefinitionRepository repository =
          NotificationDefinitionRepository(storage);
      final NotificationDefinition definition = NotificationDefinition(
        id: 'needs-review',
        applicationId: 'com.example.bank',
        name: 'Example Bank',
        sampleTitle: 'Card payment',
        sampleBody: 'Paid 12 and 15 CAD',
        extractors: <RegExpDefinition>[amount],
        rules: <NotificationRule>[
          NotificationRule(
            id: 'transaction',
            name: 'Transaction details',
            isPredefined: true,
            conditions: <NotificationCondition>[],
            actions: <NotificationAction>[
              SetTransactionFieldAction(
                target: TransactionField.amount,
                valueSource: RegExpCaptureValueSource(
                  extractorId: amount.id,
                  captureName: 'amount',
                ),
              ),
            ],
          ),
        ],
        extractorMode: NotificationExtractorMode.basic,
      );
      await repository.save(<NotificationDefinition>[definition]);

      final List<ProcessedNotificationDefinition> results =
          await NotificationDefinitionProcessor(repository).process(
            NotificationContext(
              applicationId: 'com.example.bank',
              title: 'Card payment',
              body: 'Paid 12 and 15 CAD',
              receivedAt: DateTime(2026, 9, 1),
            ),
          );

      expect(results, isEmpty);
    },
  );

  test(
    'skips an Advanced definition with an unmapped currency capture',
    () async {
      final RegExpDefinition currency =
          RegExpDefinition.createCustomRegExpDefinition(
            'Currency',
            r'(?<currency>CAD)',
          );
      final InMemoryStorage storage = InMemoryStorage(null);
      final NotificationDefinitionRepository repository =
          NotificationDefinitionRepository(storage);
      await repository.save(<NotificationDefinition>[
        NotificationDefinition(
          id: 'unmapped-currency',
          applicationId: 'com.example.bank',
          name: 'Example Bank',
          sampleTitle: 'Card payment',
          sampleBody: 'Paid 12 CAD',
          extractors: <RegExpDefinition>[currency],
          rules: <NotificationRule>[
            NotificationRule(
              id: 'transaction',
              name: 'Transaction details',
              conditions: <NotificationCondition>[],
              actions: <NotificationAction>[
                SetTransactionFieldAction(
                  target: TransactionField.currency,
                  valueSource: RegExpCaptureValueSource(
                    extractorId: currency.id,
                    captureName: 'currency',
                  ),
                ),
              ],
            ),
          ],
          extractorMode: NotificationExtractorMode.advanced,
        ),
      ]);

      final List<ProcessedNotificationDefinition> results =
          await NotificationDefinitionProcessor(repository).process(
            NotificationContext(
              applicationId: 'com.example.bank',
              title: 'Card payment',
              body: 'Paid 12 CAD',
              receivedAt: DateTime(2026, 9, 1),
            ),
          );

      expect(results, isEmpty);
    },
  );

  test(
    'propagates load failure without recording a definition alert',
    () async {
      final InMemoryAlertStore alertStore = InMemoryAlertStore();
      final NotificationContext notification = NotificationContext(
        applicationId: 'com.example.bank',
        title: 'Card payment',
        body: 'Paid 12.50 CAD',
        receivedAt: DateTime(2026, 8, 30),
      );

      final Future<List<ProcessedNotificationDefinition>> processing =
          NotificationDefinitionProcessor(
            FailingNotificationDefinitionStore(),
            alertStore: alertStore,
          ).process(notification);

      await expectLater(processing, throwsA(isA<FormatException>()));
      expect(alertStore.alerts, isEmpty);
    },
  );

  test('processes a body-dependent definition without a title', () async {
    final InMemoryStorage storage = InMemoryStorage(null);
    final NotificationDefinitionRepository repository =
        NotificationDefinitionRepository(storage);
    final InMemoryAlertStore alertStore = InMemoryAlertStore();
    await repository.save(<NotificationDefinition>[
      NotificationDefinition(
        id: 'body-pattern',
        applicationId: 'com.example.bank',
        name: 'Body pattern',
        sampleTitle: 'Card payment',
        sampleBody: 'Paid 12.50 CAD',
        extractors: <RegExpDefinition>[
          RegExpDefinition.createCustomRegExpDefinition(
            'Amount',
            r'Paid (?<amount>\d+\.\d{2})',
          ),
        ],
        rules: const <NotificationRule>[
          NotificationRule(
            id: 'rule',
            name: 'Rule',
            conditions: <NotificationCondition>[],
            actions: <NotificationAction>[],
          ),
        ],
        extractorMode: NotificationExtractorMode.advanced,
      ),
    ]);

    final List<ProcessedNotificationDefinition> results =
        await NotificationDefinitionProcessor(
          repository,
          alertStore: alertStore,
        ).process(
          NotificationContext(
            applicationId: 'com.example.bank',
            title: ' ',
            body: 'Paid 12.50 CAD',
            receivedAt: DateTime(2026, 8, 30),
          ),
        );

    expect(results, hasLength(1));
    expect(
      results.single.evaluation.extractionResults.values.single.capturesFor(
        'amount',
      ),
      <String>['12.50'],
    );
    expect(alertStore.alerts, isEmpty);
  });

  test(
    'does not alert when a shared action requirement is unavailable',
    () async {
      final InMemoryStorage storage = InMemoryStorage(null);
      final NotificationDefinitionRepository repository =
          NotificationDefinitionRepository(storage);
      final InMemoryAlertStore alertStore = InMemoryAlertStore();
      final RegExpDefinition amount =
          RegExpDefinition.createCustomRegExpDefinition(
            'Amount',
            r'Paid (?<amount>\d+\.\d{2})',
          );
      await repository.save(<NotificationDefinition>[
        NotificationDefinition(
          id: 'shared-amount',
          applicationId: 'com.example.bank',
          name: 'Shared amount',
          sampleTitle: 'Card payment',
          sampleBody: 'Paid 12.50',
          extractors: <RegExpDefinition>[amount],
          rules: const <NotificationRule>[],
          sharedActions: <NotificationAction>[
            SetTransactionFieldAction(
              target: TransactionField.amount,
              valueSource: RegExpCaptureValueSource(
                extractorId: amount.id,
                captureName: 'amount',
              ),
            ),
          ],
          extractorMode: NotificationExtractorMode.advanced,
        ),
      ]);

      final List<ProcessedNotificationDefinition> results =
          await NotificationDefinitionProcessor(
            repository,
            alertStore: alertStore,
          ).process(
            NotificationContext(
              applicationId: 'com.example.bank',
              title: 'Security notice',
              body: 'Your card settings were updated.',
              receivedAt: DateTime(2026, 9, 29),
            ),
          );

      expect(results, isEmpty);
      expect(alertStore.alerts, isEmpty);
    },
  );

  // Distinguishes a broken required regex from an expected non-match so users
  // can repair the definition instead of losing all notifications from the app.
  test('records an alert for an invalid required extractor', () async {
    final InMemoryStorage storage = InMemoryStorage(null);
    final NotificationDefinitionRepository repository =
        NotificationDefinitionRepository(storage);
    final InMemoryAlertStore alertStore = InMemoryAlertStore();
    await repository.save(<NotificationDefinition>[
      NotificationDefinition(
        id: 'broken-pattern',
        applicationId: 'com.example.bank',
        name: 'Broken pattern',
        sampleTitle: 'Card payment',
        sampleBody: 'Paid 12.50 CAD',
        extractors: <RegExpDefinition>[
          RegExpDefinition.createCustomRegExpDefinition(
            'Broken extractor',
            '[',
            isRequiredForMatch: true,
          ),
        ],
        rules: const <NotificationRule>[
          NotificationRule(
            id: 'rule',
            name: 'Rule',
            conditions: <NotificationCondition>[],
            actions: <NotificationAction>[],
          ),
        ],
        extractorMode: NotificationExtractorMode.advanced,
      ),
    ]);

    final List<ProcessedNotificationDefinition> results =
        await NotificationDefinitionProcessor(
          repository,
          alertStore: alertStore,
        ).process(
          NotificationContext(
            applicationId: 'com.example.bank',
            title: 'Card payment',
            body: 'Paid 12.50 CAD',
            receivedAt: DateTime(2026, 8, 30),
          ),
        );

    expect(results, isEmpty);
    expect(
      alertStore.alerts.single.kind,
      NotificationAlertKind.definitionInvalid,
    );
    expect(alertStore.alerts.single.definitionId, 'broken-pattern');
    expect(
      alertStore.alerts.single.message,
      'The "Broken extractor" extractor has an invalid pattern.',
    );
  });

  test(
    'invalid patterns still alert when their input field is empty',
    () async {
      final InMemoryStorage storage = InMemoryStorage(null);
      final NotificationDefinitionRepository repository =
          NotificationDefinitionRepository(storage);
      final InMemoryAlertStore alertStore = InMemoryAlertStore();
      await repository.save(<NotificationDefinition>[
        NotificationDefinition(
          id: 'broken-title',
          applicationId: 'com.example.bank',
          name: 'Broken title',
          sampleTitle: 'Card payment',
          sampleBody: 'Paid 12.50 CAD',
          extractors: <RegExpDefinition>[
            RegExpDefinition.createCustomRegExpDefinition(
              'Broken title extractor',
              '[',
              input: NotificationExtractorInput.title,
              isRequiredForMatch: true,
            ),
          ],
          rules: const <NotificationRule>[
            NotificationRule(
              id: 'rule',
              name: 'Rule',
              conditions: <NotificationCondition>[],
              actions: <NotificationAction>[],
            ),
          ],
          extractorMode: NotificationExtractorMode.advanced,
        ),
      ]);

      await NotificationDefinitionProcessor(
        repository,
        alertStore: alertStore,
      ).process(
        NotificationContext(
          applicationId: 'com.example.bank',
          title: '',
          body: 'Paid 12.50 CAD',
          receivedAt: DateTime(2026, 8, 30),
        ),
      );

      expect(
        alertStore.alerts.single.kind,
        NotificationAlertKind.definitionInvalid,
      );
    },
  );

  test('records an alert when custom extractor input is too long', () async {
    final InMemoryStorage storage = InMemoryStorage(null);
    final NotificationDefinitionRepository repository =
        NotificationDefinitionRepository(storage);
    final InMemoryAlertStore alertStore = InMemoryAlertStore();
    await repository.save(<NotificationDefinition>[
      NotificationDefinition(
        id: 'long-input',
        applicationId: 'com.example.bank',
        name: 'Long input',
        sampleTitle: 'Card payment',
        sampleBody: 'Paid 12.50 CAD',
        extractors: <RegExpDefinition>[
          RegExpDefinition.createCustomRegExpDefinition(
            'Amount',
            r'(?<amount>\d+)',
            isRequiredForMatch: true,
          ),
        ],
        rules: const <NotificationRule>[
          NotificationRule(
            id: 'rule',
            name: 'Rule',
            conditions: <NotificationCondition>[],
            actions: <NotificationAction>[],
          ),
        ],
        extractorMode: NotificationExtractorMode.advanced,
      ),
    ]);

    final List<ProcessedNotificationDefinition> results =
        await NotificationDefinitionProcessor(
          repository,
          alertStore: alertStore,
        ).process(
          NotificationContext(
            applicationId: 'com.example.bank',
            title: 'Card payment',
            body: List<String>.filled(
              RegExpDefinition.maximumCustomInputLength + 1,
              'x',
            ).join(),
            receivedAt: DateTime(2026, 9, 26),
          ),
        );

    expect(results, isEmpty);
    expect(
      alertStore.alerts.single.kind,
      NotificationAlertKind.evaluationFailed,
    );
    expect(alertStore.alerts.single.definitionId, 'long-input');
    expect(
      alertStore.alerts.single.message,
      'The notification text is too long to evaluate safely.',
    );
  });

  test(
    'records missing input when a title property action is unavailable',
    () async {
      final InMemoryStorage storage = InMemoryStorage(null);
      final NotificationDefinitionRepository repository =
          NotificationDefinitionRepository(storage);
      final InMemoryAlertStore alertStore = InMemoryAlertStore();
      await repository.save(<NotificationDefinition>[
        const NotificationDefinition(
          id: 'title-required',
          applicationId: 'com.example.bank',
          name: 'Title required',
          sampleTitle: 'Card payment',
          sampleBody: 'Paid 12.50 CAD',
          extractors: <RegExpDefinition>[],
          rules: <NotificationRule>[
            NotificationRule(
              id: 'rule',
              name: 'Rule',
              conditions: <NotificationCondition>[],
              actions: <NotificationAction>[
                SetTransactionFieldAction(
                  target: TransactionField.title,
                  valueSource: NotificationPropertyValueSource(
                    NotificationProperty.title,
                  ),
                ),
              ],
            ),
          ],
          sharedActions: <NotificationAction>[
            SetTransactionFieldAction(
              target: TransactionField.amount,
              valueSource: LiteralValueSource('12.50'),
            ),
          ],
          extractorMode: NotificationExtractorMode.advanced,
          allowMetadataOnlyNotifications: true,
        ),
      ]);

      final List<ProcessedNotificationDefinition> results =
          await NotificationDefinitionProcessor(
            repository,
            alertStore: alertStore,
          ).process(
            NotificationContext(
              applicationId: 'com.example.bank',
              title: '',
              body: 'Paid 12.50 CAD',
              receivedAt: DateTime(2026, 11, 25),
            ),
          );

      expect(results.single.evaluation.effectiveTransactionIntent, isNull);
      expect(alertStore.alerts.single.kind, NotificationAlertKind.missingInput);
      expect(alertStore.alerts.single.message, contains('title'));
    },
  );

  test('does not alert for missing input when the policy ignores it', () async {
    final InMemoryStorage storage = InMemoryStorage(null);
    final NotificationDefinitionRepository repository =
        NotificationDefinitionRepository(storage);
    final InMemoryAlertStore alertStore = InMemoryAlertStore();
    await repository.save(<NotificationDefinition>[
      const NotificationDefinition(
        id: 'ignored-title',
        applicationId: 'com.example.bank',
        name: 'Ignored missing title',
        extractors: <RegExpDefinition>[],
        rules: <NotificationRule>[
          NotificationRule(
            id: 'rule',
            name: 'Rule',
            conditions: <NotificationCondition>[],
            actions: <NotificationAction>[
              SetTransactionFieldAction(
                target: TransactionField.title,
                valueSource: NotificationPropertyValueSource(
                  NotificationProperty.title,
                ),
              ),
            ],
          ),
        ],
        sharedActions: <NotificationAction>[
          SetTransactionFieldAction(
            target: TransactionField.amount,
            valueSource: LiteralValueSource('12.50'),
          ),
        ],
        extractorMode: NotificationExtractorMode.advanced,
        missingNotificationDataPolicy: MissingNotificationDataPolicy.ignore,
        allowMetadataOnlyNotifications: true,
      ),
    ]);

    final List<ProcessedNotificationDefinition> results =
        await NotificationDefinitionProcessor(
          repository,
          alertStore: alertStore,
        ).process(
          NotificationContext(
            applicationId: 'com.example.bank',
            title: '',
            body: 'Paid 12.50 CAD',
            receivedAt: DateTime(2026, 11, 25),
          ),
        );

    expect(results.single.evaluation.effectiveTransactionIntent, isNull);
    expect(alertStore.alerts, isEmpty);
  });

  test('does not alert for an incomplete registration action', () async {
    final InMemoryStorage storage = InMemoryStorage(null);
    final NotificationDefinitionRepository repository =
        NotificationDefinitionRepository(storage);
    final InMemoryAlertStore alertStore = InMemoryAlertStore();
    await repository.save(<NotificationDefinition>[
      NotificationDefinition(
        id: 'missing-capture',
        applicationId: 'com.example.bank',
        name: 'Missing capture',
        extractors: <RegExpDefinition>[
          RegExpDefinition.createPredefinedRegExpDefinition(
            PredefinedRegExpDefinition.notificationTitle,
          ),
        ],
        rules: <NotificationRule>[
          const NotificationRule(
            id: 'set-amount',
            name: 'Set amount',
            conditions: <NotificationCondition>[],
            actions: <SetTransactionFieldAction>[
              SetTransactionFieldAction(
                target: TransactionField.amount,
                valueSource: RegExpCaptureValueSource(
                  extractorId: 'payment',
                  captureName: 'amount',
                ),
              ),
            ],
          ),
        ],
      ),
    ]);

    final List<ProcessedNotificationDefinition> results =
        await NotificationDefinitionProcessor(
          repository,
          alertStore: alertStore,
        ).process(
          NotificationContext(
            applicationId: 'com.example.bank',
            title: 'Card payment',
            body: 'Paid 12.50 CAD',
            receivedAt: DateTime(2026, 8, 30),
          ),
        );

    expect(results, isEmpty);
    expect(alertStore.alerts, isEmpty);

    final List<ProcessedNotificationDefinition> bodylessResults =
        await NotificationDefinitionProcessor(
          repository,
          alertStore: alertStore,
        ).process(
          NotificationContext(
            applicationId: 'com.example.bank',
            title: 'Card payment',
            body: ' ',
            receivedAt: DateTime(2026, 8, 30),
          ),
        );

    expect(bodylessResults, isEmpty);
    expect(alertStore.alerts, isEmpty);
  });

  test(
    'records a rule-scoped alert for a diagnostic condition failure',
    () async {
      final InMemoryStorage storage = InMemoryStorage(null);
      final NotificationDefinitionRepository repository =
          NotificationDefinitionRepository(storage);
      final InMemoryAlertStore alertStore = InMemoryAlertStore();
      await repository.save(<NotificationDefinition>[
        NotificationDefinition(
          id: 'typed-condition',
          applicationId: 'com.example.bank',
          name: 'Example Bank',
          sampleTitle: 'Card payment',
          sampleBody: 'Paid 12.50 CAD',
          extractors: <RegExpDefinition>[
            RegExpDefinition.createPredefinedRegExpDefinition(
              PredefinedRegExpDefinition.notificationTitle,
            ),
          ],
          rules: <NotificationRule>[
            const NotificationRule(
              id: 'compare-date',
              name: 'Compare date',
              conditions: <NotificationCondition>[
                ValuesGreaterThanCondition(
                  left: LiteralValueSource('2026-09-02'),
                  right: LiteralValueSource('2026-09-01T10:30:00'),
                ),
              ],
              actions: <NotificationAction>[],
            ),
          ],
          extractorMode: NotificationExtractorMode.advanced,
        ),
      ]);

      await NotificationDefinitionProcessor(
        repository,
        alertStore: alertStore,
      ).process(
        NotificationContext(
          applicationId: 'com.example.bank',
          title: 'Card payment',
          body: 'Paid 12.50 CAD',
          receivedAt: DateTime(2026, 9, 6),
        ),
      );

      expect(alertStore.alerts, hasLength(1));
      final NotificationAlert alert = alertStore.alerts.single;
      expect(alert.kind, NotificationAlertKind.evaluationFailed);
      expect(alert.definitionId, 'typed-condition');
      expect(alert.ruleId, 'compare-date');
      expect(alert.operation, 'Evaluating notification rule "Compare date"');
      expect(alert.message, contains('Both values must have the same type.'));
    },
  );

  test('does not alert for an ordinary condition non-match', () async {
    final InMemoryStorage storage = InMemoryStorage(null);
    final NotificationDefinitionRepository repository =
        NotificationDefinitionRepository(storage);
    final InMemoryAlertStore alertStore = InMemoryAlertStore();
    await repository.save(const <NotificationDefinition>[
      NotificationDefinition(
        id: 'ordinary-miss',
        applicationId: 'com.example.bank',
        name: 'Example Bank',
        sampleTitle: 'Card payment',
        sampleBody: 'Paid 12.50 CAD',
        extractors: <RegExpDefinition>[],
        rules: <NotificationRule>[
          NotificationRule(
            id: 'amount-threshold',
            name: 'Amount threshold',
            conditions: <NotificationCondition>[
              ValuesGreaterThanCondition(
                left: LiteralValueSource('10'),
                right: LiteralValueSource('20'),
              ),
            ],
            actions: <NotificationAction>[],
          ),
        ],
        extractorMode: NotificationExtractorMode.advanced,
      ),
    ]);

    await NotificationDefinitionProcessor(
      repository,
      alertStore: alertStore,
    ).process(
      NotificationContext(
        applicationId: 'com.example.bank',
        title: 'Card payment',
        body: 'Paid 12.50 CAD',
        receivedAt: DateTime(2026, 9, 6),
      ),
    );

    expect(alertStore.alerts, isEmpty);
  });
}
