import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:logging/logging.dart';
import 'package:sqflite_sqlcipher/sqflite.dart';
import 'package:waterfly_secure_storage/waterfly_secure_storage.dart';
import 'package:waterflyiii/data/database/database_provider.dart';
import 'package:waterflyiii/notifications/application/settings/notification_processing_configuration_service.dart';
import 'package:waterflyiii/notifications/application/settings/notification_processing_settings.dart';
import 'package:waterflyiii/notifications/application/shared/json_equality.dart';
import 'package:waterflyiii/notifications/data/database/notification_database_provider.dart';
import 'package:waterflyiii/notifications/data/repositories/notification_definition_repository.dart';
import 'package:waterflyiii/notifications/data/repositories/shared_preferences_notification_processing_settings_store.dart';
import 'package:waterflyiii/notifications/domain/definitions/notification_definition.dart';
import 'package:waterflyiii/notifications/domain/planning/transaction_creation_mode.dart';
import 'package:waterflyiii/notifications/domain/rules/notification_rule.dart';
import 'package:waterflyiii/notifications/domain/rules/notification_rule_processing_mode.dart';

class NotificationDatabaseRecovery {
  const NotificationDatabaseRecovery({
    this.databaseProvider = NotificationDatabaseProvider.generation,
  });

  final DatabaseProvider<Database> Function(String? generation)
  databaseProvider;
  static final Logger _log = Logger('Notifications.StorageRecovery');

  Future<void> recover({NotificationProcessingBackup? backup}) =>
      withSecureStorageLock(SecureStorageLock.notificationProcessing, () async {
        final String generation = List<int>.generate(
          16,
          (_) => Random.secure().nextInt(256),
        ).map((int value) => value.toRadixString(16).padLeft(2, '0')).join();
        final DatabaseProvider<Database> provider = databaseProvider(
          generation,
        );
        final NotificationDefinitionRepository definitions =
            NotificationDefinitionRepository.encryptedDatabase(provider);
        final List<NotificationDefinition> restored =
            (backup?.definitions ?? const <NotificationDefinition>[])
                .map(
                  (NotificationDefinition definition) => definition.copyWith(
                    transactionCreationMode: TransactionCreationMode.prompt,
                    rules: definition.rules
                        .map(
                          (NotificationRule rule) =>
                              rule.processingMode ==
                                  NotificationRuleProcessingMode.automatic
                              ? rule.copyWith(
                                  processingMode:
                                      NotificationRuleProcessingMode.prompt,
                                )
                              : rule,
                        )
                        .toList(),
                  ),
                )
                .toList();
        final File active = await NotificationDatabaseProvider.activeFile;
        final File temporary = File('${active.path}.$generation.tmp');
        bool published = false;
        try {
          final Database candidate = await provider.database;
          try {
            await definitions.save(restored);
            final List<NotificationDefinition> verified = await definitions
                .load();
            if (!jsonStructuresEqual(
              verified
                  .map((NotificationDefinition item) => item.toJson())
                  .toList(),
              restored
                  .map((NotificationDefinition item) => item.toJson())
                  .toList(),
            )) {
              throw StateError(
                'The replacement notification setup could not be verified.',
              );
            }
            await candidate.insert('notification_metadata', <String, Object?>{
              'key': SharedPreferencesNotificationProcessingSettingsStore
                  .databaseSettingsKey,
              'value': jsonEncode(
                (backup?.settings ?? NotificationProcessingSettings.defaults)
                    .toJson(),
              ),
            }, conflictAlgorithm: ConflictAlgorithm.replace);
          } finally {
            await candidate.close();
          }
          await temporary.writeAsString(
            jsonEncode(<String, String>{'generation': generation}),
            flush: true,
          );
          // Publishing is the only point that changes what other engines open.
          // Old database files and keys are intentionally left untouched.
          await temporary.rename(active.path);
          published = true;
          await const MethodChannel(
            'waterflyiii/secure_storage_persistence',
          ).invokeMethod<void>('syncNotificationGeneration');
          await databaseProvider(
            await NotificationDatabaseProvider.activeGeneration(),
          ).database;
          _log.info(
            'Notification storage replaced and verified; old storage retained.',
          );
        } catch (error, stackTrace) {
          _log.severe(
            'Notification storage recovery failed.',
            error,
            stackTrace,
          );
          // Never roll back the pointer after publication: a listener may have
          // already observed it. The replacement is complete before publishing.
          if (!published) {
            if (await temporary.exists()) await temporary.delete();
          }
          rethrow;
        }
      });
}
