import 'package:waterflyiii/notifications/application/resources/firefly_currency_resolver.dart';
import 'package:waterflyiii/notifications/application/resources/notification_currency_catalogue.dart';

class FakeCurrencyCatalogueGateway
    implements NotificationCurrencyCatalogueGateway {
  String connection = 'server-account-a';
  int fetchCount = 0;
  Object? failure;
  Future<void>? pending;
  List<FireflyCurrency> currencies = <FireflyCurrency>[
    const FireflyCurrency(
      id: '1',
      name: 'Malaysian ringgit',
      code: 'MYR',
      symbol: 'RM',
    ),
    const FireflyCurrency(
      id: '2',
      name: 'US dollar',
      code: 'USD',
      symbol: r'$',
    ),
    const FireflyCurrency(
      id: '3',
      name: 'Canadian dollar',
      code: 'CAD',
      symbol: r'$',
    ),
    const FireflyCurrency(
      id: '4',
      name: 'Hungarian forint',
      code: 'HUF',
      symbol: 'Ft',
      enabled: false,
    ),
  ];

  @override
  Future<String> connectionKey() async => connection;

  @override
  Future<List<FireflyCurrency>> fetch({Future<void>? abortTrigger}) async {
    fetchCount += 1;
    await pending;
    if (failure != null) throw failure!;
    return currencies;
  }
}

class FakeCurrencyCatalogueStore implements NotificationCurrencyCatalogueStore {
  final Map<String, NotificationCurrencySnapshot> snapshots =
      <String, NotificationCurrencySnapshot>{};
  Object? saveFailure;
  Object? loadFailure;
  @override
  Future<NotificationCurrencySnapshot?> load(String connection) async {
    if (loadFailure != null) throw loadFailure!;
    return snapshots[connection];
  }

  @override
  Future<void> save(
    String connection,
    NotificationCurrencySnapshot snapshot,
  ) async {
    if (saveFailure != null) throw saveFailure!;
    snapshots[connection] = snapshot;
  }
}
