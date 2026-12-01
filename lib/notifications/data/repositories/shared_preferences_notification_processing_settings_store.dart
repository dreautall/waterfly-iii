import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_sqlcipher/sqflite.dart';
import 'package:waterflyiii/data/database/database_provider.dart';
import 'package:waterflyiii/notifications/data/database/notification_database_provider.dart';
import 'package:waterflyiii/notifications/application/settings/notification_processing_settings.dart';

class SharedPreferencesNotificationProcessingSettingsStore
    implements NotificationProcessingSettingsStore {
  const SharedPreferencesNotificationProcessingSettingsStore({
    SharedPreferencesAsync? preferences,
    this.databaseProvider = NotificationDatabaseProvider.generation,
  }) : _preferences = preferences;

  static const String _settingsKey = 'notification_processing_settings';
  static const String databaseSettingsKey = 'processing_settings';

  final SharedPreferencesAsync? _preferences;
  final DatabaseProvider<Database> Function(String? generation)
  databaseProvider;

  SharedPreferencesAsync get _prefs => _preferences ?? SharedPreferencesAsync();

  @override
  Future<NotificationProcessingSettings> load() async {
    // Recovered generations carry their settings in the same committed database.
    // The pointer selects both together; legacy installations keep preferences.
    final String? generation =
        await NotificationDatabaseProvider.activeGeneration();
    if (generation != null) {
      final Database database = await databaseProvider(generation).database;
      final List<Map<String, Object?>> rows = await database.query(
        'notification_metadata',
        columns: <String>['value'],
        where: 'key = ?',
        whereArgs: <Object?>[databaseSettingsKey],
      );
      if (rows.length != 1) {
        throw const NotificationStorageException(
          'Notification processing settings are missing.',
        );
      }
      return NotificationProcessingSettings.fromJson(
        jsonDecode(rows.single['value']! as String) as Map<String, dynamic>,
      );
    }
    final String? encoded = await _prefs.getString(_settingsKey);
    if (encoded == null || encoded.trim().isEmpty) {
      return NotificationProcessingSettings.defaults;
    }
    try {
      return NotificationProcessingSettings.fromJson(
        jsonDecode(encoded) as Map<String, dynamic>,
      );
    } catch (_) {
      return NotificationProcessingSettings.defaults;
    }
  }

  @override
  Future<void> save(NotificationProcessingSettings settings) async {
    final String? generation =
        await NotificationDatabaseProvider.activeGeneration();
    if (generation == null) {
      await _prefs.setString(_settingsKey, jsonEncode(settings.toJson()));
    } else {
      final Database database = await databaseProvider(generation).database;
      await database.insert('notification_metadata', <String, Object?>{
        'key': databaseSettingsKey,
        'value': jsonEncode(settings.toJson()),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }
  }

  @override
  Future<void> reset() => save(NotificationProcessingSettings.defaults);
}
