import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_sqlcipher/sqflite.dart';
import 'package:waterflyiii/data/database/database_provider.dart';
import 'package:waterflyiii/notifications/data/database/notification_database_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory directory;
  const MethodChannel channel = MethodChannel(
    'com.davidmartos96.sqflite_sqlcipher',
  );

  setUpAll(() async {
    directory = await Directory.systemTemp.createTemp(
      'notification-generation-',
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall call) async {
          if (call.method == 'getDatabasesPath') return directory.path;
          throw StateError('Unexpected database operation: ${call.method}');
        });
  });

  tearDownAll(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    await directory.delete(recursive: true);
  });

  test(
    'published generation is reread instead of caching the old selection',
    () async {
      expect(await NotificationDatabaseProvider.activeGeneration(), isNull);
      final File pointer = await NotificationDatabaseProvider.activeFile;
      await pointer.writeAsString(
        '{"generation":"aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"}',
      );
      expect(
        await NotificationDatabaseProvider.activeGeneration(),
        'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa',
      );
      final File replacement = File('${pointer.path}.tmp');
      await replacement.writeAsString(
        '{"generation":"bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb"}',
      );
      await replacement.rename(pointer.path);
      expect(
        await NotificationDatabaseProvider.activeGeneration(),
        'bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb',
      );
    },
  );

  test(
    'an unreadable manifest fails closed instead of opening the original database',
    () async {
      final File pointer = await NotificationDatabaseProvider.activeFile;
      for (final String content in <String>[
        'not JSON',
        '{}',
        '{"generation":"../other"}',
      ]) {
        await pointer.writeAsString(content);
        await expectLater(
          NotificationDatabaseProvider.activeGeneration(),
          throwsFormatException,
        );
      }
    },
  );

  test(
    'an open database with corrupt data pages fails the availability probe',
    () async {
      final _OpenDatabase database = _OpenDatabase();
      await NotificationDatabaseProvider.verify(_Provider(database));
      database.corrupt = true;
      await expectLater(
        NotificationDatabaseProvider.verify(_Provider(database)),
        throwsA(isA<NotificationStorageException>()),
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

class _OpenDatabase extends Fake implements Database {
  bool corrupt = false;
  @override
  Future<List<Map<String, Object?>>> rawQuery(
    String sql, [
    List<Object?>? arguments,
  ]) async {
    expect(sql, 'PRAGMA quick_check');
    return <Map<String, Object?>>[
      <String, Object?>{
        'quick_check': corrupt ? 'database disk image is malformed' : 'ok',
      },
    ];
  }
}
