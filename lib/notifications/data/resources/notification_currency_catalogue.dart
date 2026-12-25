import 'dart:async';
import 'dart:convert';

import 'package:chopper/chopper.dart';
import 'package:cryptography/cryptography.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:waterflyiii/auth.dart';
import 'package:waterflyiii/generated/swagger_fireflyiii_api/firefly_iii.swagger.dart';
import 'package:waterflyiii/notifications/application/resources/firefly_currency_resolver.dart';
import 'package:waterflyiii/notifications/application/resources/notification_currency_catalogue.dart';

NotificationCurrencyCatalogue createNotificationCurrencyCatalogue(
  FireflyService firefly, {
  bool authenticateFromStorage = false,
}) => NotificationCurrencyCatalogue(
  gateway: ApiNotificationCurrencyCatalogueGateway(
    firefly,
    authenticateFromStorage: authenticateFromStorage,
  ),
  store: const SharedPreferencesNotificationCurrencyCatalogueStore(),
);

class ApiNotificationCurrencyCatalogueGateway
    implements NotificationCurrencyCatalogueGateway {
  const ApiNotificationCurrencyCatalogueGateway(
    this.firefly, {
    this.authenticateFromStorage = false,
    this.transportFactory,
  });
  final FireflyService firefly;
  final bool authenticateFromStorage;
  final http.Client Function()? transportFactory;

  @override
  Future<String> connectionKey() async {
    final AuthCredentials credentials = await firefly.readStoredCredentials();
    if (credentials.host == null || credentials.apiKey == null) {
      throw StateError('Notification currencies require a Firefly connection.');
    }
    // Hash credentials so snapshots cannot cross accounts on the same server.
    final String identity = jsonEncode(<Object?>[
      credentials.host,
      credentials.apiKey,
      credentials.customHeadersRaw,
    ]);
    final Hash hash = await Sha256().hash(utf8.encode(identity));
    return base64UrlEncode(hash.bytes);
  }

  @override
  Future<List<FireflyCurrency>> fetch({Future<void>? abortTrigger}) async {
    final _CatalogueAbortInterceptor abort = _CatalogueAbortInterceptor(
      abortTrigger,
    );
    http.Client? ownedTransport;
    FireflyIii? api;
    try {
      if (authenticateFromStorage || !firefly.hasApi) {
        // Background requests must not rewrite foreground sign-in state.
        final AuthCredentials credentials = await firefly
            .readStoredCredentials();
        abort.check();
        final String? host = credentials.host;
        final String? key = credentials.apiKey;
        if (host == null || key == null) {
          throw StateError('Firefly currency lookup requires authentication.');
        }
        final Uri server = Uri.parse(
          host.trim().replaceFirst(RegExp(r'/+$'), ''),
        );
        final Map<String, String> headers = <String, String>{
          'Authorization': 'Bearer ${key.trim()}',
          'Accept': 'application/json',
          ...parseCustomHeaders(credentials.customHeadersRaw ?? ''),
        };
        ownedTransport = transportFactory?.call() ?? httpClient;
        api = FireflyIii.create(
          baseUrl: server.replace(
            pathSegments: <String>[...server.pathSegments, 'api'],
          ),
          httpClient: ownedTransport,
          interceptors: <Interceptor>[
            APIRequestInterceptor(() => headers),
            abort,
          ],
        );
      } else {
        final ChopperClient client = firefly.api.client;
        api = FireflyIii.create(
          baseUrl: client.baseUrl,
          httpClient: client.httpClient,
          converter: client.converter,
          errorConverter: client.errorConverter,
          authenticator: client.authenticator,
          interceptors: <Interceptor>[...client.interceptors, abort],
        );
      }
      final List<FireflyCurrency> currencies = <FireflyCurrency>[];
      int page = 1;
      while (true) {
        abort.check();
        final Response<CurrencyArray> response = await api.v1CurrenciesGet(
          page: page,
        );
        abort.check();
        final CurrencyArray? body = response.body;
        if (!response.isSuccessful || body == null) {
          throw StateError(
            'Firefly currency lookup failed (HTTP ${response.statusCode}).',
          );
        }
        currencies.addAll(
          body.data.map(
            (CurrencyRead currency) => FireflyCurrency(
              id: currency.id,
              name: currency.attributes.name,
              code: currency.attributes.code,
              symbol: currency.attributes.symbol,
              decimalPlaces: currency.attributes.decimalPlaces ?? 2,
              enabled: currency.attributes.enabled ?? false,
            ),
          ),
        );
        if (page >= (body.meta.pagination?.totalPages ?? 1)) break;
        page += 1;
      }
      return currencies;
    } finally {
      api?.client.dispose();
      ownedTransport?.close();
    }
  }
}

class _CatalogueAbortInterceptor implements Interceptor {
  _CatalogueAbortInterceptor(this.abortTrigger) {
    abortTrigger?.then((_) => _aborted.complete());
  }

  final Future<void>? abortTrigger;
  final Completer<void> _aborted = Completer<void>();

  void check() {
    if (_aborted.isCompleted) throw http.RequestAbortedException();
  }

  @override
  Future<Response<BodyType>> intercept<BodyType>(Chain<BodyType> chain) async {
    check();
    final Response<BodyType> response = await chain.proceed(
      chain.request.copyWith(abortTrigger: abortTrigger),
    );
    check();
    return response;
  }
}

class SharedPreferencesNotificationCurrencyCatalogueStore
    implements NotificationCurrencyCatalogueStore {
  const SharedPreferencesNotificationCurrencyCatalogueStore({
    SharedPreferencesAsync? preferences,
  }) : _preferences = preferences;
  final SharedPreferencesAsync? _preferences;
  SharedPreferencesAsync get _prefs => _preferences ?? SharedPreferencesAsync();
  String _key(String connection) => 'notification_currencies_$connection';

  @override
  Future<NotificationCurrencySnapshot?> load(String connection) async {
    final String? encoded = await _prefs.getString(_key(connection));
    if (encoded == null) return null;
    final Map<String, dynamic> data =
        jsonDecode(encoded) as Map<String, dynamic>;
    return NotificationCurrencySnapshot(
      updatedAt: DateTime.parse(data['updatedAt'] as String),
      currencies: (data['currencies'] as List<dynamic>).map((dynamic value) {
        final Map<String, dynamic> currency = value as Map<String, dynamic>;
        return FireflyCurrency(
          id: currency['id'] as String,
          name: currency['name'] as String,
          code: currency['code'] as String,
          symbol: currency['symbol'] as String,
          decimalPlaces: currency['decimalPlaces'] as int,
          enabled: currency['enabled'] as bool,
        );
      }).toList(),
    );
  }

  @override
  Future<void> save(String connection, NotificationCurrencySnapshot snapshot) =>
      _prefs.setString(
        _key(connection),
        jsonEncode(<String, Object>{
          'updatedAt': snapshot.updatedAt.toUtc().toIso8601String(),
          'currencies': snapshot.currencies
              .map(
                (FireflyCurrency currency) => <String, Object>{
                  'id': currency.id,
                  'name': currency.name,
                  'code': currency.code,
                  'symbol': currency.symbol,
                  'decimalPlaces': currency.decimalPlaces,
                  'enabled': currency.enabled,
                },
              )
              .toList(),
        }),
      );
}
