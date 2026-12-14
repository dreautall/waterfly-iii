import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:waterflyiii/generated/l10n/app_localizations.dart';
import 'package:waterflyiii/notifications/application/resources/notification_currency_catalogue.dart';
import 'package:waterflyiii/notifications/application/resources/firefly_currency_resolver.dart';
import 'package:waterflyiii/notifications/presentation/settings/pages/notification_currencies_page.dart';
import 'package:waterflyiii/notifications/presentation/shared/notification_page_header.dart';

import '../../../support/fake_notification_currency_catalogue.dart';

void main() {
  late FakeCurrencyCatalogueGateway gateway;
  late FakeCurrencyCatalogueStore store;
  late NotificationCurrencyCatalogue catalogue;
  setUp(() {
    gateway = FakeCurrencyCatalogueGateway();
    store = FakeCurrencyCatalogueStore();
    catalogue = NotificationCurrencyCatalogue(gateway: gateway, store: store);
  });
  tearDown(() => catalogue.dispose());

  Future<void> openPage(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(430, 1300));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: S.localizationsDelegates,
        supportedLocales: S.supportedLocales,
        home: NotificationCurrenciesPage(catalogue: catalogue),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'shows enabled currencies and hides disabled currencies without editing controls',
    (WidgetTester tester) async {
      await openPage(tester);
      expect(find.byType(NotificationPageHeader), findsOneWidget);
      expect(find.text('MYR'), findsOneWidget);
      expect(find.text('RM'), findsOneWidget);
      expect(find.text('Disabled currencies'), findsNothing);
      expect(find.text('Ft'), findsNothing);
      expect(find.text('Shared symbol'), findsNWidgets(2));
      expect(find.byType(TextField), findsNothing);
      expect(gateway.fetchCount, 1);
      await tester.tap(find.text('Refresh from Firefly'));
      await tester.pumpAndSettle();
      expect(gateway.fetchCount, 2);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('content starts below the shared header without duplicate insets', (
    WidgetTester tester,
  ) async {
    await openPage(tester);
    final double headerBottom = tester
        .getBottomLeft(find.byType(NotificationPageHeader))
        .dy;
    final double descriptionTop = tester
        .getTopLeft(
          find.text(
            'These codes and symbols help find amounts in notifications. They come from your connected Firefly III server.',
          ),
        )
        .dy;
    expect(descriptionTop, closeTo(headerBottom, 1));
    expect(find.byIcon(Icons.sync), findsOneWidget);
    for (final Divider divider in tester.widgetList<Divider>(
      find.byType(Divider),
    )) {
      expect(divider.thickness, 1);
    }
  });

  testWidgets(
    'empty catalogue reports missing recognition rather than a refresh failure',
    (WidgetTester tester) async {
      gateway.currencies = <FireflyCurrency>[];
      await openPage(tester);
      expect(catalogue.error, isNull);
      expect(find.text('No saved currency list yet'), findsNothing);
      expect(
        find.textContaining('No enabled currencies are available'),
        findsOneWidget,
      );
      expect(find.text('Enabled currencies'), findsNothing);
    },
  );

  testWidgets(
    'failed refresh keeps visible saved data and reports the failure',
    (WidgetTester tester) async {
      await catalogue.load(forceRefresh: true);
      gateway.failure = StateError('offline');
      await openPage(tester);
      await tester.tap(find.text('Refresh from Firefly'));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Could not refresh currencies. The last saved list is still in use.',
        ),
        findsOneWidget,
      );
      expect(find.text('RM'), findsOneWidget);
      expect(catalogue.snapshot, isNotNull);
    },
  );

  testWidgets(
    'first-load failure offers retry without a success-shaped empty list',
    (WidgetTester tester) async {
      gateway.failure = StateError('offline');
      await openPage(tester);
      expect(
        find.text(
          'Could not load currencies from Firefly III. Check your connection and try refreshing again.',
        ),
        findsOneWidget,
      );
      expect(find.text('No saved currency list yet'), findsOneWidget);
      expect(find.text('RM'), findsNothing);
      gateway.failure = null;
      await tester.tap(find.text('Refresh from Firefly'));
      await tester.pumpAndSettle();
      expect(find.text('RM'), findsOneWidget);
      expect(catalogue.error, isNull);
    },
  );
}
