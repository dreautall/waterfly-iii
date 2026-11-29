import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const MethodChannel _persistenceChannel = MethodChannel(
  'waterflyiii/secure_storage_persistence',
);

void mockSecureStoragePersistence({Future<void> Function()? persist}) {
  int nextToken = 0;
  final Map<String, String> owners = <String, String>{};
  final Map<String, List<Completer<String>>> waiting =
      <String, List<Completer<String>>>{};
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(_persistenceChannel, (MethodCall call) async {
        if (call.method == 'persist') {
          if (persist != null) await persist();
          return null;
        }
        final Map<Object?, Object?> arguments =
            call.arguments as Map<Object?, Object?>;
        final String name = arguments['name']! as String;
        if (call.method == 'acquire') {
          if (owners.containsKey(name)) {
            final Completer<String> ready = Completer<String>();
            (waiting[name] ??= <Completer<String>>[]).add(ready);
            return ready.future;
          }
          return owners[name] = '${++nextToken}';
        }
        if (call.method == 'release') {
          expect(arguments['token'], owners.remove(name));
          if (waiting[name]?.isNotEmpty ?? false) {
            final String token = '${++nextToken}';
            owners[name] = token;
            waiting[name]!.removeAt(0).complete(token);
          }
          return null;
        }
        throw StateError('Unexpected persistence operation: ${call.method}');
      });
}

void clearSecureStoragePersistenceMock() {
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(_persistenceChannel, null);
}
