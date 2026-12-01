import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';
import 'package:waterfly_secure_storage/waterfly_secure_storage.dart';
import 'package:waterflyiii/data/http/deadline_http_client.dart';
import 'package:waterflyiii/auth.dart';

import '../../support/mock_secure_storage_persistence.dart';

void main() {
  final HttpOverrides? originalHttpOverrides = HttpOverrides.current;
  TestWidgetsFlutterBinding.ensureInitialized();
  HttpOverrides.global = originalHttpOverrides;
  late HttpServer server;
  late DeadlineHttpClient client;
  final List<Timer> trickles = <Timer>[];

  setUp(() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    client = DeadlineHttpClient(
      IOClient(),
      timeout: const Duration(milliseconds: 150),
    );
  });

  tearDown(() async {
    for (final Timer timer in trickles) {
      timer.cancel();
    }
    trickles.clear();
    client.close();
    await server.close(force: true);
  });

  Uri uri(String path) =>
      Uri.http('${server.address.address}:${server.port}', path);

  test('aborts waiting for headers and permits the next operation', () async {
    server.listen((HttpRequest request) async {
      if (request.uri.path == '/hang') {
        return;
      }
      request.response.write('next operation');
      await request.response.close();
    });

    await expectLater(
      client.get(uri('/hang')),
      throwsA(isA<http.RequestAbortedException>()),
    );
    expect((await client.get(uri('/next'))).body, 'next operation');
  });

  test(
    'a cancelled request terminates before recovery obtains the processing lease',
    () async {
      mockSecureStoragePersistence();
      addTearDown(clearSecureStoragePersistenceMock);
      server.listen((HttpRequest request) {});
      bool processorStopped = false;
      bool lateSideEffect = false;
      final Future<void> processing = withSecureStorageLock(
        SecureStorageLock.notificationProcessing,
        () async {
          try {
            await client.post(
              uri('/automatic-transaction'),
              body: 'transaction',
            );
            lateSideEffect = true;
          } finally {
            processorStopped = true;
          }
        },
      );
      final Future<void> failed = expectLater(
        processing,
        throwsA(isA<http.RequestAbortedException>()),
      );
      final Future<void> recovery = withSecureStorageLock(
        SecureStorageLock.notificationProcessing,
        () async {
          expect(processorStopped, isTrue);
          expect(lateSideEffect, isFalse);
        },
      );
      await Future.wait(<Future<void>>[failed, recovery]);
      expect(lateSideEffect, isFalse);
    },
  );

  test('trickling response data cannot extend the overall deadline', () async {
    int chunks = 0;
    server.listen((HttpRequest request) async {
      request.response.bufferOutput = false;
      request.response.write('first');
      await request.response.flush();
      trickles.add(
        Timer.periodic(const Duration(milliseconds: 20), (Timer timer) {
          chunks++;
          request.response.write('more');
        }),
      );
    });

    await expectLater(
      client.get(uri('/trickle')),
      throwsA(isA<http.RequestAbortedException>()),
    );
    expect(chunks, greaterThan(1));
  });

  test('forwards POST body and preserves a complete response', () async {
    server.listen((HttpRequest request) async {
      expect(request.method, 'POST');
      expect(request.headers.value('x-test'), 'preserved');
      final List<int> body = await request.fold(
        <int>[],
        (List<int> all, List<int> chunk) => all..addAll(chunk),
      );
      request.response.statusCode = HttpStatus.created;
      request.response.headers.set('x-response', 'preserved');
      request.response.add(body);
      await request.response.close();
    });

    final http.Response response = await client.post(
      uri('/complete'),
      headers: <String, String>{'x-test': 'preserved'},
      body: 'transaction body',
    );
    expect(response.statusCode, HttpStatus.created);
    expect(response.headers['x-response'], 'preserved');
    expect(response.body, 'transaction body');
  });

  for (final String hangingPath in <String>[
    '/api/v1/about',
    '/api/v1/currencies/primary',
    '/api/v1/configuration/app.timezone',
  ]) {
    test(
      'listener client factory bounds authentication at $hangingPath',
      () async {
        final List<DeadlineHttpClient> clients = <DeadlineHttpClient>[];
        final List<String> paths = <String>[];
        addTearDown(() {
          for (final DeadlineHttpClient client in clients) {
            client.close();
          }
        });
        server.listen((HttpRequest request) async {
          final String path = request.uri.path;
          paths.add(path);
          if (path == hangingPath) return;
          request.response.headers.contentType = ContentType.json;
          request.response.write(
            jsonEncode(
              path == '/api/v1/about'
                  ? <String, Object>{
                      'data': <String, String>{
                        'version': '6.5.0',
                        'api_version': '6.5.0',
                      },
                    }
                  : <String, Object>{
                      'data': <String, Object>{
                        'id': '1',
                        'type': 'currencies',
                        'attributes': <String, Object>{
                          'code': 'EUR',
                          'name': 'Euro',
                          'symbol': 'EUR',
                          'decimal_places': 2,
                        },
                      },
                    },
            ),
          );
          await request.response.close();
        });
        final FireflyService firefly = FireflyService(
          httpClientFactory: () {
            final DeadlineHttpClient client = DeadlineHttpClient(
              IOClient(),
              timeout: const Duration(milliseconds: 150),
            );
            clients.add(client);
            return client;
          },
        );
        addTearDown(firefly.dispose);
        await expectLater(
          firefly.signIn(uri('').toString(), 'synthetic-key'),
          throwsA(isA<http.RequestAbortedException>()),
        );
        expect(paths, contains(hangingPath));
        expect(firefly.signedIn, isFalse);
      },
    );
  }
}
