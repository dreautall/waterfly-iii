import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:waterflyiii/auth.dart';
import 'package:waterflyiii/generated/l10n/app_localizations.dart';
import 'package:waterflyiii/generated/swagger_fireflyiii_api/firefly_iii.swagger.dart';
import 'package:waterflyiii/pages/accounts.dart';
import 'package:waterflyiii/settings.dart';

class _TestFireflyService extends FireflyService {
  _TestFireflyService(this.api);

  @override
  final FireflyIii api;
}

void main() {
  testWidgets('account pages start at one, advance, and restart on refresh', (
    WidgetTester tester,
  ) async {
    final List<int> requestedPages = <int>[];
    final FireflyIii api = FireflyIii.create(
      baseUrl: Uri.parse('https://example.invalid/api'),
      httpClient: MockClient((http.Request request) async {
        requestedPages.add(int.parse(request.url.queryParameters['page']!));
        return http.Response(
          '{"data":[],"meta":{}}',
          200,
          headers: <String, String>{'content-type': 'application/json'},
        );
      }),
    );
    final FireflyService service = _TestFireflyService(api);
    final SettingsProvider settings = SettingsProvider();
    addTearDown(() {
      api.client.dispose();
      service.dispose();
      settings.dispose();
    });

    await tester.pumpWidget(
      MultiProvider(
        providers: <SingleChildWidget>[
          ChangeNotifierProvider<FireflyService>.value(value: service),
          ChangeNotifierProvider<SettingsProvider>.value(value: settings),
        ],
        child: MaterialApp(
          localizationsDelegates: <LocalizationsDelegate<dynamic>>[
            S.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: S.supportedLocales,
          home: const Scaffold(
            body: AccountDetails(accountType: AccountTypeFilter.asset),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(requestedPages, <int>[1]);

    final PagedListView<int, AccountRead> list = tester
        .widget<PagedListView<int, AccountRead>>(
          find.byType(PagedListView<int, AccountRead>),
        );
    expect(list.state.error, isNull);
    list.fetchNextPage();
    await tester.pumpAndSettle();
    expect(requestedPages, <int>[1, 2]);

    await tester
        .widget<RefreshIndicator>(find.byType(RefreshIndicator))
        .onRefresh();
    await tester.pumpAndSettle();
    expect(requestedPages, <int>[1, 2, 1]);
    expect(tester.takeException(), isNull);
  });
}
