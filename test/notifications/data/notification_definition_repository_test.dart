import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:waterflyiii/notifications/application/definitions/notification_definition_preset_factory.dart';
import 'package:waterflyiii/notifications/application/migrations/pending_notification_migration_completion_service.dart';
import 'package:waterflyiii/notifications/application/processing/notification_definition_processor.dart';
import 'package:waterflyiii/notifications/application/resources/firefly_currency_resolver.dart';
import 'package:waterflyiii/notifications/application/resources/notification_currency_catalogue.dart';
import 'package:waterflyiii/notifications/domain/definitions/notification_context.dart';
import 'package:waterflyiii/notifications/data/migrations/legacy_notification_definition_migrator.dart';
import 'package:waterflyiii/notifications/domain/definitions/notification_definition.dart';
import 'package:waterflyiii/notifications/data/repositories/notification_definition_repository.dart';
import 'package:waterflyiii/notifications/data/repositories/notification_definition_storage.dart';
import 'package:waterflyiii/notifications/domain/rules/notification_rule.dart';
import 'package:waterflyiii/notifications/domain/extractors/reg_exp_definition.dart';
import 'package:waterflyiii/notifications/domain/extractors/reg_exp_evaluation_result.dart';
import 'package:waterflyiii/notifications/domain/actions/notification_action.dart';
import 'package:waterflyiii/notifications/domain/actions/set_transaction_field_action.dart';
import 'package:waterflyiii/notifications/domain/transactions/transaction_field.dart';
import 'package:waterflyiii/notifications/domain/value_sources/firefly_resource_value_source.dart';
import 'package:waterflyiii/notifications/application/stores/notification_definition_store.dart';
import 'package:waterflyiii/notifications/domain/alerts/notification_alert.dart';
import 'package:waterflyiii/notifications/domain/planning/transaction_creation_mode.dart';

import '../../support/fake_notification_currency_catalogue.dart';
import '../support/in_memory_notification_stores.dart';

class _CurrencyGateway implements FireflyCurrencyGateway {
  const _CurrencyGateway(this.currencies);

  final List<FireflyCurrency> currencies;

  @override
  Future<List<FireflyCurrency>> search(String query) async => currencies;
}

class InMemoryNotificationDefinitionStorage
    implements NotificationDefinitionStorage {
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

class ConcurrentInitializationStorage
    extends InMemoryNotificationDefinitionStorage {
  final Completer<void> _initialReadsCompleted = Completer<void>();
  int _initialReadCount = 0;

  @override
  Future<Map<String, dynamic>?> read() async {
    final Map<String, dynamic>? existing = data;
    if (existing != null) return existing;
    _initialReadCount += 1;
    if (_initialReadCount == 2) {
      _initialReadsCompleted.complete();
    }
    await _initialReadsCompleted.future;
    return existing;
  }
}

class _AtomicStorage extends InMemoryNotificationDefinitionStorage
    implements AtomicNotificationDefinitionStorage {
  @override
  Future<T> mutate<T>(
    NotificationDefinitionStorageMutation<T> Function(Map<String, dynamic>)
    mutation,
  ) async => mutation(data!).value;
}

class InMemoryNotificationDefinitionMigrator
    implements NotificationDefinitionMigrator {
  InMemoryNotificationDefinitionMigrator(this.definitions);

  final List<NotificationDefinition> definitions;
  int migrationCount = 0;

  @override
  Future<List<NotificationDefinition>> migrate() async {
    migrationCount += 1;
    return definitions;
  }
}

class CleanableNotificationDefinitionMigrator
    extends InMemoryNotificationDefinitionMigrator
    implements NotificationDefinitionMigrationCleanup {
  CleanableNotificationDefinitionMigrator(super.definitions, {this.onCleanup});

  final void Function()? onCleanup;
  int cleanupCount = 0;

  @override
  Future<void> cleanupMigratedSettings() {
    cleanupCount += 1;
    onCleanup?.call();
    return Future<void>.value();
  }
}

class DelayedNotificationDefinitionMigrator
    implements
        NotificationDefinitionMigrator,
        NotificationDefinitionMigrationCleanup {
  DelayedNotificationDefinitionMigrator(this._release);

  final Future<void> _release;
  int migrationCount = 0;
  int cleanupCount = 0;

  @override
  Future<List<NotificationDefinition>> migrate() async {
    migrationCount += 1;
    await _release;
    return const <NotificationDefinition>[];
  }

  @override
  Future<void> cleanupMigratedSettings() async {
    cleanupCount += 1;
  }
}

class FailingWriteNotificationDefinitionStorage
    implements NotificationDefinitionStorage {
  @override
  Future<Map<String, dynamic>?> read() async => null;

  @override
  Future<void> write(Map<String, dynamic> value) =>
      Future<void>.error(StateError('Database write failed'));

  @override
  Future<NotificationDefinitionInitializationResult> initializeIfAbsent(
    Map<String, dynamic> value,
  ) => Future<NotificationDefinitionInitializationResult>.error(
    StateError('Database write failed'),
  );
}

void main() {
  group('NotificationDefinitionRepository', () {
    test(
      'defers pending migration before processor recovery and completes on the next delivery',
      () async {
        final FakeCurrencyCatalogueGateway gateway =
            FakeCurrencyCatalogueGateway();
        final FakeCurrencyCatalogueStore currencyStore =
            FakeCurrencyCatalogueStore();
        final NotificationCurrencyCatalogue catalogue =
            NotificationCurrencyCatalogue(
              gateway: gateway,
              store: currencyStore,
            );
        addTearDown(catalogue.dispose);
        final _AtomicStorage storage = _AtomicStorage();
        final NotificationDefinitionRepository repository =
            NotificationDefinitionRepository(
              storage,
              currencyTokensLoader: catalogue.readTokens,
            );
        const NotificationDefinitionPresetFactory presets =
            NotificationDefinitionPresetFactory();
        final List<RegExpDefinition> extractors = presets.basicExtractors();
        final NotificationDefinition pending = NotificationDefinition(
          id: 'legacy:com.example.bank',
          applicationId: 'com.example.bank',
          name: 'Example Bank',
          extractors: extractors,
          rules: const <NotificationRule>[],
          sharedActions: presets.standardTransactionRule(extractors).actions,
          extractorMode: NotificationExtractorMode.basic,
          transactionCreationMode: TransactionCreationMode.prompt,
          requiresMigrationReview: true,
          migrationReviewIssues: const <NotificationMigrationIssue>{
            NotificationMigrationIssue.sampleMissing,
          },
        );
        await repository.save(<NotificationDefinition>[pending]);
        final Map<String, dynamic>? initialData = storage.data;
        final InMemoryNotificationAlertStore alerts =
            InMemoryNotificationAlertStore(<NotificationAlert>[
              NotificationAlert.failure(
                kind: NotificationAlertKind.migrationNeedsReview,
                operation: 'Reviewing imported notification settings',
                message: 'A sample is needed.',
                definitionId: pending.id,
                applicationId: pending.applicationId,
                migrationIssue: NotificationMigrationIssue.sampleMissing,
              ),
            ]);
        final PendingNotificationMigrationCompletionService completion =
            PendingNotificationMigrationCompletionService(
              definitionStore: repository,
              alertStore: alerts,
              currencyResolver: FireflyCurrencyResolver(
                _CurrencyGateway(gateway.currencies),
              ),
            );
        final NotificationContext notification = NotificationContext(
          applicationId: pending.applicationId,
          title: 'Card payment',
          body: 'USD 12.50',
          receivedAt: DateTime(2026, 12, 14),
        );
        final List<NotificationDefinition> registered = await repository.load();
        expect(registered.single.extractors.first.currencyTokens, isEmpty);

        final PendingNotificationMigrationCompletionResult deferred =
            await completion.complete(notification);

        expect(deferred.attempted, isFalse);
        expect(storage.data, same(initialData));
        expect(
          PendingNotificationMigrationCompletionService.isPendingAutomaticCompletion(
            (await repository.load()).single,
          ),
          isTrue,
        );
        expect(
          alerts.alerts.map((NotificationAlert alert) => alert.migrationIssue),
          <NotificationMigrationIssue>[
            NotificationMigrationIssue.sampleMissing,
          ],
        );

        final NotificationDefinitionProcessor processor =
            NotificationDefinitionProcessor(
              repository,
              alertStore: alerts,
              currencyCatalogue: catalogue,
            );
        expect(
          await processor.process(notification, definitions: registered),
          isEmpty,
        );
        expect(gateway.fetchCount, 1);
        final PendingNotificationMigrationCompletionResult completed =
            await completion.complete(notification);
        expect(completed.attempted, isTrue);
        expect(
          completed.definition?.status,
          NotificationDefinitionStatus.ready,
        );
        expect(completed.definition?.migrationReviewIssues, isEmpty);
        expect(alerts.alerts, isEmpty);
        expect(
          (await processor.process(
            notification,
          )).single.evaluation.effectiveTransactionIntent,
          isNotNull,
        );
      },
    );

    for (final String catalogueState in <String>[
      'saved',
      'missing',
      'offline',
      'empty',
    ]) {
      test(
        'missing-settings migration uses $catalogueState catalogue without unbound presets',
        () async {
          DateTime now = DateTime.utc(2026, 12, 14);
          final FakeCurrencyCatalogueGateway gateway =
              FakeCurrencyCatalogueGateway();
          final FakeCurrencyCatalogueStore currencyStore =
              FakeCurrencyCatalogueStore();
          if (catalogueState == 'saved' || catalogueState == 'empty') {
            currencyStore.snapshots[gateway.connection] =
                NotificationCurrencySnapshot(
                  updatedAt: now,
                  currencies: catalogueState == 'saved'
                      ? gateway.currencies
                      : const <FireflyCurrency>[],
                );
          }
          if (catalogueState == 'offline') {
            gateway.failure = StateError('offline');
          }
          final NotificationCurrencyCatalogue catalogue =
              NotificationCurrencyCatalogue(
                gateway: gateway,
                store: currencyStore,
                clock: () => now,
              );
          addTearDown(catalogue.dispose);
          final _AtomicStorage storage = _AtomicStorage();
          final NotificationDefinitionRepository repository =
              NotificationDefinitionRepository(
                storage,
                currencyTokensLoader: catalogue.readTokens,
              );
          const NotificationDefinition pending = NotificationDefinition(
            id: 'legacy:com.example.bank',
            applicationId: 'com.example.bank',
            name: 'Example Bank',
            extractors: <RegExpDefinition>[],
            rules: <NotificationRule>[],
            requiresMigrationReview: true,
            migrationReviewIssues: <NotificationMigrationIssue>{
              NotificationMigrationIssue.missingSettings,
            },
          );
          await repository.save(const <NotificationDefinition>[pending]);
          final InMemoryNotificationAlertStore alerts =
              InMemoryNotificationAlertStore();
          final PendingNotificationMigrationCompletionService completion =
              PendingNotificationMigrationCompletionService(
                definitionStore: repository,
                alertStore: alerts,
                currencyTokensLoader: catalogue.ensureTokens,
                currencyResolver: FireflyCurrencyResolver(
                  _CurrencyGateway(gateway.currencies),
                ),
              );
          final NotificationContext notification = NotificationContext(
            applicationId: pending.applicationId,
            title: 'Card payment',
            body: 'RM12.50',
            receivedAt: now,
          );
          final Map<String, dynamic>? initialData = storage.data;
          PendingNotificationMigrationCompletionResult result = await completion
              .complete(notification);

          if (catalogueState == 'offline' || catalogueState == 'empty') {
            expect(result.attempted, isFalse);
            expect(storage.data, same(initialData));
            final NotificationDefinition deferred =
                (await repository.load()).single;
            expect(deferred.extractors, isEmpty);
            expect(deferred.sampleBody, isNull);
            expect(
              PendingNotificationMigrationCompletionService.isPendingAutomaticCompletion(
                deferred,
              ),
              isTrue,
            );
            expect(deferred.migrationReviewIssues, <NotificationMigrationIssue>{
              NotificationMigrationIssue.missingSettings,
            });
            expect(
              alerts.alerts.any(
                (NotificationAlert alert) =>
                    alert.migrationIssue ==
                    NotificationMigrationIssue.amountNotFound,
              ),
              isFalse,
            );
            gateway.failure = null;
            if (catalogueState == 'empty') {
              await catalogue.load(forceRefresh: true);
            } else {
              now = now.add(const Duration(minutes: 5));
            }
            result = await completion.complete(notification);
          }

          expect(result.attempted, isTrue);
          expect(result.definition?.status, NotificationDefinitionStatus.ready);
          expect(result.definition?.migrationReviewIssues, isEmpty);
          expect(result.definition?.sampleBody, 'RM12.50');
          expect(
            result.definition!.extractors.every(
              (RegExpDefinition extractor) =>
                  extractor.currencyTokens?.contains('RM') ?? false,
            ),
            isTrue,
          );
          expect(
            gateway.fetchCount,
            catalogueState == 'saved'
                ? 0
                : catalogueState == 'offline'
                ? 2
                : 1,
          );
          final NotificationDefinition reloaded =
              (await repository.load()).single;
          final List<ProcessedNotificationDefinition> processed =
              await NotificationDefinitionProcessor(
                repository,
                alertStore: alerts,
                currencyCatalogue: catalogue,
              ).process(
                notification,
                definitions: <NotificationDefinition>[reloaded],
              );
          expect(
            processed.single.evaluation.effectiveTransactionIntent,
            isNotNull,
          );
          expect(alerts.alerts, isEmpty);
        },
      );
    }

    test(
      'unreadable currency tokens do not block loading or atomic edits',
      () async {
        final _AtomicStorage storage = _AtomicStorage();
        final NotificationDefinitionRepository repository =
            NotificationDefinitionRepository(
              storage,
              currencyTokensLoader: () async =>
                  throw const FormatException('Corrupt catalogue'),
            );
        final RegExpDefinition custom =
            RegExpDefinition.createCustomRegExpDefinition(
              'Amount',
              r'(?<amount>\d+)',
            );
        final NotificationDefinition definition = NotificationDefinition(
          id: 'custom',
          applicationId: 'bank',
          name: 'Bank',
          createdAt: DateTime(2026, 12, 11),
          extractors: <RegExpDefinition>[custom],
          rules: const <NotificationRule>[],
        );
        await repository.save(<NotificationDefinition>[definition]);
        expect((await repository.load()).single.toJson(), definition.toJson());
        await repository.mutate<void>((
          List<NotificationDefinition> definitions,
        ) {
          definitions[0] = definitions.single.copyWith(name: 'Renamed');
          return const NotificationDefinitionMutation<void>.changed(null);
        });
        expect((await repository.load()).single.name, 'Renamed');
        await repository.mutate<void>((
          List<NotificationDefinition> definitions,
        ) {
          definitions.clear();
          return const NotificationDefinitionMutation<void>.changed(null);
        });
        expect(await repository.load(), isEmpty);
      },
    );

    // Verifies a first-time installation starts with no definitions instead of
    // failing on a missing preferences document.
    test('loads an empty list when no definitions have been stored', () async {
      final NotificationDefinitionRepository repository =
          NotificationDefinitionRepository(
            InMemoryNotificationDefinitionStorage(),
          );

      expect(await repository.load(), isEmpty);
    });

    // Verifies repository JSON persistence retains the identifiers needed by
    // later evaluator and diagnostics lookups.
    test('saves and restores executable notification definitions', () async {
      final InMemoryNotificationDefinitionStorage storage =
          InMemoryNotificationDefinitionStorage();
      final NotificationDefinitionRepository repository =
          NotificationDefinitionRepository(storage);
      const NotificationDefinition definition = NotificationDefinition(
        id: 'bank-payments',
        applicationId: 'com.example.bank',
        name: 'Example Bank payments',
        extractors: <RegExpDefinition>[],
        rules: <NotificationRule>[],
      );

      await repository.save(<NotificationDefinition>[definition]);
      final List<NotificationDefinition> definitions = await repository.load();

      expect(storage.data?['definitions'], hasLength(1));
      expect(definitions.single.id, definition.id);
      expect(definitions.single.applicationId, definition.applicationId);
      expect(definitions.single.name, definition.name);
    });

    test('persists an extractor input override', () async {
      final InMemoryNotificationDefinitionStorage storage =
          InMemoryNotificationDefinitionStorage();
      final NotificationDefinitionRepository repository =
          NotificationDefinitionRepository(storage);
      final RegExpDefinition amount =
          RegExpDefinition.createPredefinedRegExpDefinition(
            PredefinedRegExpDefinition.amount,
            input: NotificationExtractorInput.title,
          );
      final NotificationDefinition definition = NotificationDefinition(
        id: 'bank-payments',
        applicationId: 'com.example.bank',
        name: 'Example Bank payments',
        extractors: <RegExpDefinition>[amount],
        rules: <NotificationRule>[],
      );

      await repository.save(<NotificationDefinition>[definition]);
      final RegExpDefinition restored =
          (await repository.load()).single.extractors.single;

      final RegExpEvaluationResult result = restored.evaluate(
        NotificationContext(
          applicationId: definition.applicationId,
          applicationName: definition.name,
          title: 'Card payment 268.87 UAH',
          body: 'Remaining balance 4,200.00 UAH',
          receivedAt: DateTime(2026, 11, 20),
        ),
      );
      expect(restored.input, NotificationExtractorInput.title);
      expect(result.capturesFor('amount'), <String>['268.87']);
    });

    test(
      'binds the current catalogue after each reload without rewriting saved presets',
      () async {
        final InMemoryNotificationDefinitionStorage storage =
            InMemoryNotificationDefinitionStorage();
        List<String> tokens = <String>['MYR', 'RM'];
        final NotificationDefinitionRepository repository =
            NotificationDefinitionRepository(
              storage,
              currencyTokensLoader: () async => tokens,
            );
        final RegExpDefinition amount =
            RegExpDefinition.createPredefinedRegExpDefinition(
              PredefinedRegExpDefinition.amount,
            );
        final NotificationDefinition definition = NotificationDefinition(
          id: 'bank',
          applicationId: 'bank',
          name: 'Bank',
          createdAt: DateTime(2026, 12, 11),
          extractors: <RegExpDefinition>[amount],
          rules: <NotificationRule>[],
        );
        final NotificationContext notification = NotificationContext(
          title: 'Transfer',
          body: 'RM 1,000.00',
          receivedAt: DateTime(2026, 12, 11),
        );
        await repository.save(<NotificationDefinition>[definition]);
        final NotificationDefinition loaded = (await repository.load()).single;
        expect(
          loaded.extractors.single.evaluate(notification).capturesFor('amount'),
          <String>['1,000.00'],
        );
        expect(loaded.toJson(), definition.toJson());
        await repository.save(<NotificationDefinition>[loaded]);
        tokens = <String>['USD', r'$'];
        final RegExpDefinition rebound =
            (await repository.load()).single.extractors.single;
        expect(rebound.id, amount.id);
        expect(rebound.regExpSource, amount.regExpSource);
        expect(rebound.evaluate(notification).hasMatches, isFalse);
      },
    );

    test('restores edited predefined extractor patterns', () async {
      final InMemoryNotificationDefinitionStorage storage =
          InMemoryNotificationDefinitionStorage();
      final NotificationDefinitionRepository repository =
          NotificationDefinitionRepository(storage);
      final RegExpDefinition amount =
          RegExpDefinition.createPredefinedRegExpDefinition(
            PredefinedRegExpDefinition.amount,
          ).copyWith(source: r'Paid (?<amount>\d+\.\d{2})');
      final NotificationDefinition definition = NotificationDefinition(
        id: 'bank-payments',
        applicationId: 'com.example.bank',
        name: 'Example Bank payments',
        extractors: <RegExpDefinition>[amount],
        rules: <NotificationRule>[],
      );

      await repository.save(<NotificationDefinition>[definition]);
      final List<NotificationDefinition> definitions = await repository.load();

      expect(
        definitions.single.extractors.single.regExpSource,
        amount.regExpSource,
      );
      expect(
        definitions.single.extractors.single.predefinedType,
        PredefinedRegExpDefinition.amount,
      );
    });

    test('removes persisted display names from resource references', () async {
      final InMemoryNotificationDefinitionStorage storage =
          InMemoryNotificationDefinitionStorage();
      const NotificationDefinition definition = NotificationDefinition(
        id: 'bank-payments',
        applicationId: 'com.example.bank',
        name: 'Example Bank payments',
        extractors: <RegExpDefinition>[],
        rules: <NotificationRule>[],
        sharedActions: <NotificationAction>[
          SetTransactionFieldAction(
            target: TransactionField.sourceAccount,
            valueSource: FireflyResourceValueSource(
              resourceKind: FireflyResourceKind.account,
              resourceId: '42',
            ),
          ),
        ],
      );
      final Map<String, dynamic> serialized = definition.toJson();
      final Map<String, dynamic> source =
          ((serialized['sharedActions'] as List<dynamic>).single
                  as Map<String, dynamic>)['valueSource']
              as Map<String, dynamic>;
      source['displayName'] = 'Old account name';
      storage.data = <String, dynamic>{
        'definitions': <Map<String, dynamic>>[serialized],
      };

      await NotificationDefinitionRepository(storage).load();

      final Map<String, dynamic> rewrittenSource =
          (((storage.data!['definitions'] as List<dynamic>).single
                          as Map<String, dynamic>)['sharedActions']
                      as List<dynamic>)
                  .single['valueSource']
              as Map<String, dynamic>;
      expect(rewrittenSource, isNot(contains('displayName')));
      expect(rewrittenSource['resourceId'], '42');
    });

    // Ensures migration is a one-time copy-forward operation and cannot create
    // duplicate definitions every time a notification is processed.
    test('migrates only when the new definitions document is absent', () async {
      final InMemoryNotificationDefinitionStorage storage =
          InMemoryNotificationDefinitionStorage();
      const NotificationDefinition migratedDefinition = NotificationDefinition(
        id: 'legacy:com.example.bank',
        applicationId: 'com.example.bank',
        name: 'Example Bank',
        extractors: <RegExpDefinition>[],
        rules: <NotificationRule>[],
      );
      final InMemoryNotificationDefinitionMigrator migrator =
          InMemoryNotificationDefinitionMigrator(const <NotificationDefinition>[
            migratedDefinition,
          ]);
      final NotificationDefinitionRepository repository =
          NotificationDefinitionRepository(storage, migrator: migrator);

      expect((await repository.load()).single.id, migratedDefinition.id);
      expect(migrator.migrationCount, 1);
      expect(storage.data?['definitions'], hasLength(1));

      expect((await repository.load()).single.id, migratedDefinition.id);
      expect(migrator.migrationCount, 1);
    });

    test(
      'concurrent migration cannot replace initialized definitions',
      () async {
        final ConcurrentInitializationStorage storage =
            ConcurrentInitializationStorage();
        final Completer<void> releaseCompetingMigration = Completer<void>();
        const NotificationDefinition migratedDefinition =
            NotificationDefinition(
              id: 'legacy:com.example.bank',
              applicationId: 'com.example.bank',
              name: 'Example Bank',
              extractors: <RegExpDefinition>[],
              rules: <NotificationRule>[],
            );
        final CleanableNotificationDefinitionMigrator winningMigrator =
            CleanableNotificationDefinitionMigrator(
              const <NotificationDefinition>[migratedDefinition],
              onCleanup: releaseCompetingMigration.complete,
            );
        final NotificationDefinitionRepository winningRepository =
            NotificationDefinitionRepository(
              storage,
              migrator: winningMigrator,
            );
        final DelayedNotificationDefinitionMigrator competingMigrator =
            DelayedNotificationDefinitionMigrator(
              releaseCompetingMigration.future,
            );
        final NotificationDefinitionRepository competingRepository =
            NotificationDefinitionRepository(
              storage,
              migrator: competingMigrator,
            );

        final Future<List<NotificationDefinition>> winningLoad =
            winningRepository.load();
        final Future<List<NotificationDefinition>> competingLoad =
            competingRepository.load();
        final List<List<NotificationDefinition>> results = await Future.wait(
          <Future<List<NotificationDefinition>>>[winningLoad, competingLoad],
        );

        expect(
          results.map(
            (List<NotificationDefinition> definitions) => definitions.single.id,
          ),
          everyElement(migratedDefinition.id),
        );
        expect(storage.data?['definitions'], hasLength(1));
        expect(winningMigrator.cleanupCount, 1);
        expect(competingMigrator.migrationCount, 1);
        expect(competingMigrator.cleanupCount, 0);
      },
    );

    // Ensures an initialized but empty database remains empty rather than
    // unexpectedly importing legacy listeners after a user deletes all rules.
    test(
      'does not migrate when an empty definitions document exists',
      () async {
        final InMemoryNotificationDefinitionStorage storage =
            InMemoryNotificationDefinitionStorage()
              ..data = <String, dynamic>{'definitions': <dynamic>[]};
        final InMemoryNotificationDefinitionMigrator migrator =
            InMemoryNotificationDefinitionMigrator(
              const <NotificationDefinition>[
                NotificationDefinition(
                  id: 'legacy:com.example.bank',
                  applicationId: 'com.example.bank',
                  name: 'Example Bank',
                  extractors: <RegExpDefinition>[],
                  rules: <NotificationRule>[],
                ),
              ],
            );
        final NotificationDefinitionRepository repository =
            NotificationDefinitionRepository(storage, migrator: migrator);

        expect(await repository.load(), isEmpty);
        expect(migrator.migrationCount, 0);
      },
    );

    // Verifies legacy settings are deleted only after the migrated definitions
    // can be read back, preserving a recoverable source if persistence fails.
    test('cleans up legacy settings after migration is persisted', () async {
      final InMemoryNotificationDefinitionStorage storage =
          InMemoryNotificationDefinitionStorage();
      bool definitionsWerePersistedBeforeCleanup = false;
      final CleanableNotificationDefinitionMigrator migrator =
          CleanableNotificationDefinitionMigrator(
            const <NotificationDefinition>[
              NotificationDefinition(
                id: 'legacy:com.example.bank',
                applicationId: 'com.example.bank',
                name: 'Example Bank',
                extractors: <RegExpDefinition>[],
                rules: <NotificationRule>[],
              ),
            ],
            onCleanup: () {
              definitionsWerePersistedBeforeCleanup =
                  storage.data?['definitions'] != null;
            },
          );
      final NotificationDefinitionRepository repository =
          NotificationDefinitionRepository(storage, migrator: migrator);

      await repository.load();

      expect(definitionsWerePersistedBeforeCleanup, isTrue);
      expect(migrator.cleanupCount, 1);
    });

    // Ensures a failed database write leaves legacy settings intact instead of
    // deleting the only copy of a user's notification configuration.
    test('does not clean up legacy settings when persistence fails', () async {
      final CleanableNotificationDefinitionMigrator migrator =
          CleanableNotificationDefinitionMigrator(
            const <NotificationDefinition>[],
          );
      final NotificationDefinitionRepository repository =
          NotificationDefinitionRepository(
            FailingWriteNotificationDefinitionStorage(),
            migrator: migrator,
          );

      await expectLater(repository.load(), throwsStateError);

      expect(migrator.cleanupCount, 0);
    });
  });
}
