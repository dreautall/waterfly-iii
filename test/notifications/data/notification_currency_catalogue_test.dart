import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:waterflyiii/auth.dart';
import 'package:waterflyiii/generated/swagger_fireflyiii_api/firefly_iii.swagger.dart';
import 'package:waterflyiii/notifications/application/resources/firefly_currency_resolver.dart';
import 'package:waterflyiii/notifications/application/resources/notification_currency_catalogue.dart';
import 'package:waterflyiii/notifications/data/resources/notification_currency_catalogue.dart';
import '../../support/fake_notification_currency_catalogue.dart';

class _Firefly extends Fake implements FireflyService {
  @override
  bool get hasApi => true;
  @override
  late FireflyIii api;
  AuthCredentials credentials = const AuthCredentials(
    host: 'https://example.test',
    apiKey: 'synthetic-a',
  );
  Future<AuthCredentials>? pendingCredentials;
  @override
  Future<AuthCredentials> readStoredCredentials() async =>
      pendingCredentials == null ? credentials : await pendingCredentials!;
  int signInCount = 0;
  @override
  Future<bool> signInFromStorage() async {
    signInCount += 1;
    return true;
  }
}

class _Preferences extends Fake implements SharedPreferencesAsync {
  final Map<String, String> values = <String, String>{};
  @override
  Future<String?> getString(String key) async => values[key];
  @override
  Future<void> setString(String key, String value) async => values[key] = value;
}

class _AbortableClient extends http.BaseClient {
  final List<http.BaseRequest> requests = <http.BaseRequest>[];
  bool aborted = false;
  bool closed = false;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    requests.add(request);
    if (request case http.Abortable(
      :final Future<void>? abortTrigger,
    ) when abortTrigger != null) {
      await abortTrigger;
      aborted = true;
      throw http.RequestAbortedException(request.url);
    }
    throw StateError('Currency requests must propagate cancellation.');
  }

  @override
  void close() => closed = true;
}

void main() {
  test(
    'cancellation during credential loading never starts authentication or HTTP',
    () async {
      final Completer<AuthCredentials> credentials =
          Completer<AuthCredentials>();
      final Completer<void> abort = Completer<void>();
      final _Firefly firefly = _Firefly()
        ..pendingCredentials = credentials.future;
      int transports = 0;
      final Future<void> failed = expectLater(
        ApiNotificationCurrencyCatalogueGateway(
          firefly,
          authenticateFromStorage: true,
          transportFactory: () {
            transports++;
            return MockClient((_) async => http.Response('{}', 200));
          },
        ).fetch(abortTrigger: abort.future),
        throwsA(isA<http.RequestAbortedException>()),
      );
      abort.complete();
      credentials.complete(firefly.credentials);
      await failed;
      expect(transports, 0);
      expect(firefly.signInCount, 0);
    },
  );

  testWidgets(
    'timeout aborts the HTTP request without closing shared transport',
    (WidgetTester tester) async {
      final _AbortableClient client = _AbortableClient();
      final _Firefly firefly = _Firefly()
        ..api = FireflyIii.create(
          baseUrl: Uri.parse('https://example.test'),
          httpClient: client,
        );
      addTearDown(firefly.api.client.dispose);
      final _Preferences preferences = _Preferences();
      final NotificationCurrencyCatalogue catalogue =
          NotificationCurrencyCatalogue(
            gateway: ApiNotificationCurrencyCatalogueGateway(firefly),
            store: SharedPreferencesNotificationCurrencyCatalogueStore(
              preferences: preferences,
            ),
          );
      addTearDown(catalogue.dispose);
      final Future<void> failed = expectLater(
        catalogue.ensureTokens(),
        throwsA(isA<TimeoutException>()),
      );
      await tester.pump();
      expect(client.requests, hasLength(1));
      await tester.pump(const Duration(seconds: 30));
      await failed;
      await tester.pump();
      expect(client.aborted, isTrue);
      expect(client.closed, isFalse);
      expect(client.requests, hasLength(1));
      expect(preferences.values, isEmpty);
      expect(firefly.signInCount, 0);
    },
  );

  testWidgets('late page responses never start another page after timeout', (
    WidgetTester tester,
  ) async {
    final Completer<void> release = Completer<void>();
    final List<int> pages = <int>[];
    final _Firefly firefly = _Firefly()
      ..api = FireflyIii.create(
        baseUrl: Uri.parse('https://example.test'),
        httpClient: MockClient((http.Request request) async {
          final int page = int.parse(request.url.queryParameters['page']!);
          pages.add(page);
          if (page == 1) await release.future;
          return http.Response(
            jsonEncode(<String, Object>{
              'data': <Object>[],
              'meta': <String, Object>{
                'pagination': <String, int>{
                  'current_page': page,
                  'total_pages': 2,
                },
              },
              'links': <String, Object>{},
            }),
            200,
            headers: <String, String>{'content-type': 'application/json'},
          );
        }),
      );
    addTearDown(firefly.api.client.dispose);
    final _Preferences preferences = _Preferences();
    final NotificationCurrencyCatalogue catalogue =
        NotificationCurrencyCatalogue(
          gateway: ApiNotificationCurrencyCatalogueGateway(firefly),
          store: SharedPreferencesNotificationCurrencyCatalogueStore(
            preferences: preferences,
          ),
        );
    addTearDown(catalogue.dispose);
    final Future<void> failed = expectLater(
      catalogue.ensureTokens(),
      throwsA(isA<TimeoutException>()),
    );
    await tester.pump();
    expect(pages, <int>[1]);
    await tester.pump(const Duration(seconds: 30));
    await failed;
    release.complete();
    await tester.pump();
    expect(pages, <int>[1]);
    expect(preferences.values, isEmpty);
  });

  test(
    'background lookup uses stored request credentials without signing in',
    () async {
      final _Firefly firefly = _Firefly();
      final _Preferences preferences = _Preferences();
      firefly.credentials = const AuthCredentials(
        host: 'https://example.test/firefly/',
        apiKey: 'synthetic-a',
        customHeadersRaw: 'X-Example: test',
      );
      final MockClient transport = MockClient((http.Request request) async {
        expect(request.url.path, '/firefly/api/v1/currencies');
        expect(request.headers['Authorization'], 'Bearer synthetic-a');
        expect(request.headers['X-Example'], 'test');
        return http.Response(
          '{"data":[],"meta":{"pagination":{"total_pages":1}},"links":{}}',
          200,
          headers: <String, String>{'content-type': 'application/json'},
        );
      });
      final NotificationCurrencyCatalogue catalogue =
          NotificationCurrencyCatalogue(
            gateway: ApiNotificationCurrencyCatalogueGateway(
              firefly,
              authenticateFromStorage: true,
              transportFactory: () => transport,
            ),
            store: SharedPreferencesNotificationCurrencyCatalogueStore(
              preferences: preferences,
            ),
          );
      addTearDown(catalogue.dispose);
      expect(await catalogue.ensureTokens(), isEmpty);
      expect(firefly.signInCount, 0);
      expect(preferences.values, hasLength(1));
    },
  );

  test('manual refresh can replace an unreadable saved catalogue', () async {
    final _Preferences preferences = _Preferences();
    final FakeCurrencyCatalogueGateway gateway = FakeCurrencyCatalogueGateway();
    preferences.values['notification_currencies_${gateway.connection}'] =
        '{invalid';
    final NotificationCurrencyCatalogue catalogue =
        NotificationCurrencyCatalogue(
          gateway: gateway,
          store: SharedPreferencesNotificationCurrencyCatalogueStore(
            preferences: preferences,
          ),
        );
    addTearDown(catalogue.dispose);
    await catalogue.load(refreshIfStale: true);
    expect(catalogue.error, isA<FormatException>());
    expect(gateway.fetchCount, 0);
    await catalogue.load(forceRefresh: true);
    expect(catalogue.error, isNull);
    expect(await catalogue.readTokens(), contains('RM'));
  });
  test('on-demand lookup repairs malformed persisted JSON', () async {
    final _Preferences preferences = _Preferences();
    final FakeCurrencyCatalogueGateway gateway = FakeCurrencyCatalogueGateway();
    final String key = 'notification_currencies_${gateway.connection}';
    preferences.values[key] = '{invalid';
    final NotificationCurrencyCatalogue catalogue =
        NotificationCurrencyCatalogue(
          gateway: gateway,
          store: SharedPreferencesNotificationCurrencyCatalogueStore(
            preferences: preferences,
          ),
        );
    addTearDown(catalogue.dispose);
    expect(await catalogue.ensureTokens(), contains('RM'));
    expect(jsonDecode(preferences.values[key]!), isA<Map<String, dynamic>>());
    expect(await catalogue.readTokens(), contains('RM'));
    expect(gateway.fetchCount, 1);
  });
  test(
    'fetches all pages including disabled currencies using the injected API transport',
    () async {
      final List<int> requested = <int>[];
      final _Firefly firefly = _Firefly();
      final MockClient client = MockClient((http.Request request) async {
        expect(request.url.path, '/v1/currencies');
        final int page = int.parse(request.url.queryParameters['page']!);
        requested.add(page);
        return http.Response(
          jsonEncode(<String, Object>{
            'data': <Object>[
              <String, Object>{
                'id': '$page',
                'type': 'currencies',
                'attributes': <String, Object>{
                  'name': page == 1 ? 'Ringgit' : 'Forint',
                  'code': page == 1 ? 'MYR' : 'HUF',
                  'symbol': page == 1 ? 'RM' : 'Ft',
                  'enabled': page == 1,
                  'decimal_places': page == 1 ? 2 : 0,
                },
              },
            ],
            'meta': <String, Object>{
              'pagination': <String, int>{
                'current_page': page,
                'total_pages': 2,
              },
            },
            'links': <String, Object>{},
          }),
          200,
          headers: <String, String>{'content-type': 'application/json'},
        );
      });
      firefly.api = FireflyIii.create(
        baseUrl: Uri.parse('https://example.test'),
        httpClient: client,
      );
      addTearDown(firefly.api.client.dispose);
      final List<FireflyCurrency> currencies =
          await ApiNotificationCurrencyCatalogueGateway(firefly).fetch();
      expect(firefly.signInCount, 0);
      expect(requested, <int>[1, 2]);
      expect(
        currencies.map((FireflyCurrency currency) => currency.code),
        <String>['MYR', 'HUF'],
      );
      expect(currencies.last.enabled, isFalse);
      expect(currencies.last.decimalPlaces, 0);
    },
  );

  test(
    'non-success responses fail explicitly instead of producing an empty catalogue',
    () async {
      final _Firefly firefly = _Firefly();
      firefly.api = FireflyIii.create(
        baseUrl: Uri.parse('https://example.test'),
        httpClient: MockClient(
          (http.Request request) async => http.Response('offline', 503),
        ),
      );
      addTearDown(firefly.api.client.dispose);
      await expectLater(
        ApiNotificationCurrencyCatalogueGateway(firefly).fetch(),
        throwsStateError,
      );
    },
  );

  test(
    'keys separate accounts and servers without storing credentials in preference names',
    () async {
      final _Firefly firefly = _Firefly();
      final ApiNotificationCurrencyCatalogueGateway gateway =
          ApiNotificationCurrencyCatalogueGateway(firefly);
      final String first = await gateway.connectionKey();
      expect(await gateway.connectionKey(), first);
      firefly.credentials = const AuthCredentials(
        host: 'https://example.test',
        apiKey: 'synthetic-b',
      );
      final String otherAccount = await gateway.connectionKey();
      firefly.credentials = const AuthCredentials(
        host: 'https://other.test',
        apiKey: 'synthetic-a',
      );
      expect(await gateway.connectionKey(), isNot(first));
      expect(otherAccount, isNot(first));
      expect(first, isNot(contains('synthetic')));
      expect(first, isNot(contains('example')));
    },
  );

  test(
    'persistent snapshots roundtrip enabled state, tokens and last successful refresh per connection',
    () async {
      final _Preferences preferences = _Preferences();
      final SharedPreferencesNotificationCurrencyCatalogueStore store =
          SharedPreferencesNotificationCurrencyCatalogueStore(
            preferences: preferences,
          );
      final NotificationCurrencySnapshot snapshot =
          NotificationCurrencySnapshot(
            updatedAt: DateTime.utc(2026, 12, 11),
            currencies: const <FireflyCurrency>[
              FireflyCurrency(
                id: '1',
                name: 'Ringgit',
                code: 'MYR',
                symbol: 'RM',
              ),
              FireflyCurrency(
                id: '2',
                name: 'Forint',
                code: 'HUF',
                symbol: 'Ft',
                enabled: false,
              ),
            ],
          );
      await store.save('connection-a', snapshot);
      final NotificationCurrencySnapshot restored = (await store.load(
        'connection-a',
      ))!;
      expect(restored.updatedAt, snapshot.updatedAt);
      expect(restored.tokens, <String>['MYR', 'RM']);
      expect(restored.currencies.last.enabled, isFalse);
      expect(await store.load('connection-b'), isNull);
    },
  );
}
