import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_sqlcipher/sqflite.dart';
import 'package:waterflyiii/data/database/database_provider.dart';
import 'package:waterflyiii/notifications/application/settings/notification_processing_configuration_service.dart';
import 'package:waterflyiii/notifications/application/settings/notification_processing_settings.dart';
import 'package:waterflyiii/notifications/data/database/notification_database_provider.dart';
import 'package:waterflyiii/notifications/data/database/notification_database_recovery.dart';
import 'package:waterflyiii/notifications/data/repositories/notification_definition_repository.dart';
import 'package:waterflyiii/notifications/data/repositories/shared_preferences_notification_processing_settings_store.dart';
import 'package:waterflyiii/notifications/domain/actions/set_transaction_field_action.dart';
import 'package:waterflyiii/notifications/domain/conditions/notification_condition.dart';
import 'package:waterflyiii/notifications/domain/definitions/notification_context.dart';
import 'package:waterflyiii/notifications/domain/definitions/notification_definition.dart';
import 'package:waterflyiii/notifications/domain/evaluation/notification_definition_evaluator.dart';
import 'package:waterflyiii/notifications/domain/extractors/reg_exp_definition.dart';
import 'package:waterflyiii/notifications/domain/planning/transaction_creation_mode.dart';
import 'package:waterflyiii/notifications/domain/rules/notification_rule.dart';
import 'package:waterflyiii/notifications/domain/rules/notification_rule_processing_mode.dart';
import 'package:waterflyiii/notifications/domain/transactions/transaction_field.dart';
import 'package:waterflyiii/notifications/domain/value_sources/literal_value_source.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const MethodChannel sql = MethodChannel(
    'com.davidmartos96.sqflite_sqlcipher',
  );
  const MethodChannel persistence = MethodChannel(
    'waterflyiii/secure_storage_persistence',
  );
  late Directory directory;
  late Map<String?, _Database> databases;
  late _Preferences preferences;
  late bool interruptPreparation;
  late int publications;

  DatabaseProvider<Database> provider(String? generation) => _Provider(
    databases.putIfAbsent(
      generation,
      () => _Database(
        beforeClose: () {
          if (interruptPreparation) {
            throw StateError('Interrupted before publication');
          }
        },
      ),
    ),
  );

  SharedPreferencesNotificationProcessingSettingsStore settings() =>
      SharedPreferencesNotificationProcessingSettingsStore(
        preferences: preferences,
        databaseProvider: provider,
      );

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('notification-recovery-');
    databases = <String?, _Database>{};
    preferences = _Preferences();
    interruptPreparation = false;
    publications = 0;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(sql, (MethodCall call) async {
          if (call.method == 'getDatabasesPath') return directory.path;
          throw StateError('Unexpected database call: ${call.method}');
        });
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(persistence, (MethodCall call) async {
          switch (call.method) {
            case 'acquire':
              return 'test-lease';
            case 'release':
              return null;
            case 'syncNotificationGeneration':
              publications++;
              return null;
            default:
              throw StateError('Unexpected persistence call: ${call.method}');
          }
        });
  });

  tearDown(() async {
    for (final MethodChannel channel in <MethodChannel>[sql, persistence]) {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    }
    await directory.delete(recursive: true);
  });

  test(
    'restore disables explicit automatic rules before publishing the definitions',
    () async {
      const NotificationRule automaticRule = NotificationRule(
        id: 'automatic',
        name: 'Payment',
        processingMode: NotificationRuleProcessingMode.automatic,
        conditions: <NotificationCondition>[],
        actions: <SetTransactionFieldAction>[
          SetTransactionFieldAction(
            target: TransactionField.title,
            valueSource: LiteralValueSource('Payment'),
          ),
        ],
      );
      final NotificationDefinition original = NotificationDefinition(
        id: 'bank',
        applicationId: 'com.example.bank',
        name: 'Bank',
        createdAt: DateTime(2026, 11, 30),
        transactionCreationMode: TransactionCreationMode.automatic,
        extractors: const <RegExpDefinition>[],
        rules: <NotificationRule>[
          automaticRule,
          automaticRule.copyWith(
            id: 'ignored',
            processingMode: NotificationRuleProcessingMode.ignore,
          ),
        ],
      );
      await NotificationDatabaseRecovery(databaseProvider: provider).recover(
        backup: NotificationProcessingBackup(
          definitions: <NotificationDefinition>[original],
          settings: NotificationProcessingSettings.defaults,
        ),
      );
      final String? generation =
          await NotificationDatabaseProvider.activeGeneration();
      final NotificationDefinition restored =
          (await NotificationDefinitionRepository.encryptedDatabase(
            provider(generation),
          ).load()).single;
      expect(
        original.rules.first.processingMode,
        NotificationRuleProcessingMode.automatic,
      );
      expect(
        restored.rules.last.processingMode,
        NotificationRuleProcessingMode.ignore,
      );
      expect(
        NotificationDefinitionEvaluator(
              extractors: restored.extractors,
              rules: restored.rules,
              transactionCreationMode: restored.transactionCreationMode,
            )
            .evaluate(
              NotificationContext(
                title: 'Payment',
                body: 'Paid 12.50 CAD',
                receivedAt: DateTime(2026, 11, 30),
              ),
            )
            .effectiveTransactionIntent
            ?.mode,
        TransactionCreationMode.prompt,
      );
      expect(publications, 1);
    },
  );

  test('an unpublished replacement never changes legacy settings', () async {
    const NotificationProcessingSettings original =
        NotificationProcessingSettings(
          historyStorageMode: NotificationHistoryStorageMode.disabled,
          historyRetention: NotificationHistoryRetention.forever,
        );
    await settings().save(original);
    final Map<String, String> originalPreferences = Map<String, String>.of(
      preferences.values,
    );
    interruptPreparation = true;
    await expectLater(
      NotificationDatabaseRecovery(databaseProvider: provider).recover(),
      throwsStateError,
    );
    expect(await NotificationDatabaseProvider.activeGeneration(), isNull);
    expect((await settings().load()).toJson(), original.toJson());
    expect(preferences.values, originalPreferences);
    expect(publications, 0);
    final _Database prepared = databases.values.single;
    expect(
      prepared.metadata.containsKey(
        SharedPreferencesNotificationProcessingSettingsStore
            .databaseSettingsKey,
      ),
      isTrue,
    );
  });

  test(
    'settings switch with publication and stay isolated from retained generations',
    () async {
      const String originalGeneration = 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa';
      await (await NotificationDatabaseProvider.activeFile).writeAsString(
        jsonEncode(<String, String>{'generation': originalGeneration}),
      );
      const NotificationProcessingSettings original =
          NotificationProcessingSettings(
            historyStorageMode: NotificationHistoryStorageMode.metadataOnly,
            historyRetention: NotificationHistoryRetention.forever,
          );
      await settings().save(original);
      interruptPreparation = true;
      await expectLater(
        NotificationDatabaseRecovery(databaseProvider: provider).recover(),
        throwsStateError,
      );
      expect(
        await NotificationDatabaseProvider.activeGeneration(),
        originalGeneration,
      );
      expect((await settings().load()).toJson(), original.toJson());

      interruptPreparation = false;
      await NotificationDatabaseRecovery(databaseProvider: provider).recover();
      expect(
        await NotificationDatabaseProvider.activeGeneration(),
        isNot(originalGeneration),
      );
      expect(
        (await settings().load()).toJson(),
        NotificationProcessingSettings.defaults.toJson(),
      );
      await settings().save(
        const NotificationProcessingSettings(
          historyStorageMode: NotificationHistoryStorageMode.disabled,
        ),
      );
      expect(
        (await settings().load()).historyStorageMode,
        NotificationHistoryStorageMode.disabled,
      );
      expect(
        jsonDecode(
          databases[originalGeneration]!
              .metadata[SharedPreferencesNotificationProcessingSettingsStore
              .databaseSettingsKey]!,
        ),
        original.toJson(),
      );
    },
  );
}

class _Provider implements DatabaseProvider<Database> {
  const _Provider(this.value);
  final Database value;
  @override
  Future<Database> get database async => value;
}

class _Preferences extends Fake implements SharedPreferencesAsync {
  final Map<String, String> values = <String, String>{};
  @override
  Future<String?> getString(String key) async => values[key];
  @override
  Future<void> setString(String key, String value) async {
    values[key] = value;
  }
}

class _Database extends Fake implements Database, Transaction {
  _Database({required this.beforeClose});
  final void Function() beforeClose;
  final Map<String, String> metadata = <String, String>{};
  final Map<String, Map<String, Object?>> definitions =
      <String, Map<String, Object?>>{};

  @override
  Future<T> transaction<T>(
    Future<T> Function(Transaction txn) action, {
    bool? exclusive,
  }) => action(this);

  @override
  Future<int> insert(
    String table,
    Map<String, Object?> values, {
    String? nullColumnHack,
    ConflictAlgorithm? conflictAlgorithm,
  }) async {
    switch (table) {
      case 'notification_metadata':
        metadata[values['key']! as String] = values['value']! as String;
      case 'notification_definitions':
        definitions[values['id']! as String] = Map<String, Object?>.of(values);
      default:
        throw StateError('Unexpected insert: $table');
    }
    return 1;
  }

  @override
  Future<int> delete(
    String table, {
    String? where,
    List<Object?>? whereArgs,
  }) async {
    expect(table, 'notification_definitions');
    final int count = definitions.length;
    definitions.clear();
    return count;
  }

  @override
  Future<List<Map<String, Object?>>> query(
    String table, {
    bool? distinct,
    List<String>? columns,
    String? where,
    List<Object?>? whereArgs,
    String? groupBy,
    String? having,
    String? orderBy,
    int? limit,
    int? offset,
  }) async {
    if (table == 'notification_metadata') {
      final String? value = metadata[whereArgs!.single];
      return <Map<String, Object?>>[
        if (value != null) <String, Object?>{'value': value},
      ];
    }
    expect(table, 'notification_definitions');
    final List<String> ids = definitions.keys.toList()..sort();
    return ids.map((String id) => definitions[id]!).toList();
  }

  @override
  Future<void> close() async => beforeClose();
}
