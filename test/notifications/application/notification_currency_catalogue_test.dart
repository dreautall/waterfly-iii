import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:waterflyiii/notifications/application/resources/notification_currency_catalogue.dart';
import '../../support/fake_notification_currency_catalogue.dart';

void main() {
  late FakeCurrencyCatalogueGateway gateway;
  late FakeCurrencyCatalogueStore store;
  late NotificationCurrencyCatalogue catalogue;
  late DateTime now;
  setUp(() {
    gateway = FakeCurrencyCatalogueGateway();
    store = FakeCurrencyCatalogueStore();
    now = DateTime.utc(2026, 12, 11);
    catalogue = NotificationCurrencyCatalogue(
      gateway: gateway,
      store: store,
      clock: () => now,
    );
  });
  tearDown(() => catalogue.dispose());

  test(
    'on-demand lookup fetches and persists only a missing catalogue',
    () async {
      expect(await catalogue.ensureTokens(), contains('RM'));
      expect(gateway.fetchCount, 1);
      expect(store.snapshots[gateway.connection]!.tokens, contains('RM'));
      now = now.add(const Duration(days: 3));
      gateway.failure = StateError('offline');
      expect(await catalogue.ensureTokens(), contains('RM'));
      expect(gateway.fetchCount, 1);
    },
  );

  test('on-demand lookup repairs an unreadable catalogue', () async {
    store.loadFailure = const FormatException('Invalid saved catalogue');
    expect(await catalogue.ensureTokens(), contains('RM'));
    expect(gateway.fetchCount, 1);
    expect(store.snapshots[gateway.connection]!.tokens, contains('RM'));
  });

  test(
    'failed recovery backs off; manual refresh bypasses the delay',
    () async {
      gateway.failure = StateError('offline');
      await expectLater(catalogue.ensureTokens(), throwsStateError);
      gateway.failure = null;
      await expectLater(catalogue.ensureTokens(), throwsStateError);
      expect(gateway.fetchCount, 1);
      now = now.add(const Duration(minutes: 5));
      expect(await catalogue.ensureTokens(), contains('RM'));
      expect(gateway.fetchCount, 2);

      store.snapshots.clear();
      gateway.failure = StateError('offline');
      await expectLater(catalogue.ensureTokens(), throwsStateError);
      gateway.failure = null;
      await catalogue.load(forceRefresh: true);
      expect(catalogue.error, isNull);
      expect(await catalogue.readTokens(), contains('RM'));
      expect(gateway.fetchCount, 4);
    },
  );

  test(
    'connection changes do not inherit another connection retry delay',
    () async {
      gateway.failure = StateError('offline');
      await expectLater(catalogue.ensureTokens(), throwsStateError);
      gateway.connection = 'server-account-b';
      gateway.failure = null;
      expect(await catalogue.ensureTokens(), contains('RM'));
      expect(gateway.fetchCount, 2);
      expect(store.snapshots.keys, <String>['server-account-b']);
    },
  );

  test('concurrent on-demand lookups share one fetch', () async {
    final Completer<void> pending = Completer<void>();
    gateway.pending = pending.future;
    final Future<List<String>> first = catalogue.ensureTokens();
    final Future<List<String>> second = catalogue.ensureTokens();
    await Future<void>.delayed(Duration.zero);
    expect(gateway.fetchCount, 1);
    pending.complete();
    expect(
      await Future.wait(<Future<List<String>>>[first, second]),
      everyElement(contains('RM')),
    );
    expect(gateway.fetchCount, 1);
  });

  testWidgets('recovery times out and never persists a late response', (
    WidgetTester tester,
  ) async {
    final Completer<void> pending = Completer<void>();
    gateway.pending = pending.future;
    final Future<void> failed = expectLater(
      catalogue.ensureTokens(),
      throwsA(isA<TimeoutException>()),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 30));
    await failed;
    expect(store.snapshots, isEmpty);
    pending.complete();
    await tester.pump();
    expect(store.snapshots, isEmpty);
    expect(catalogue.snapshot, isNull);
  });

  test(
    'first setup fetches once and disabled currencies are not recognized',
    () async {
      await catalogue.load(refreshIfMissing: true);
      expect(gateway.fetchCount, 1);
      expect(
        await catalogue.readTokens(),
        containsAll(<String>['MYR', 'RM', 'USD', r'$']),
      );
      expect(await catalogue.readTokens(), isNot(contains('Ft')));
      expect(catalogue.snapshot!.currencies, hasLength(4));
      now = now.add(const Duration(days: 3));
      await catalogue.load(refreshIfMissing: true);
      expect(gateway.fetchCount, 1);
    },
  );

  test(
    'page refreshes only stale snapshots; manual refresh always fetches',
    () async {
      await catalogue.load(refreshIfStale: true);
      now = now.add(const Duration(hours: 23, minutes: 59));
      await catalogue.load(refreshIfStale: true);
      expect(gateway.fetchCount, 1);
      now = now.add(const Duration(minutes: 1));
      await catalogue.load(refreshIfStale: true);
      expect(gateway.fetchCount, 2);
      await catalogue.load(forceRefresh: true);
      expect(gateway.fetchCount, 3);
    },
  );

  test(
    'failed refresh and failed persistence retain saved catalogue and timestamp',
    () async {
      await catalogue.load(forceRefresh: true);
      final NotificationCurrencySnapshot original = catalogue.snapshot!;
      gateway.failure = StateError('offline');
      await catalogue.load(forceRefresh: true);
      expect(catalogue.snapshot, same(original));
      expect(catalogue.error, same(gateway.failure));
      gateway.failure = null;
      store.saveFailure = StateError('disk full');
      await catalogue.load(forceRefresh: true);
      expect(catalogue.snapshot, same(original));
      expect(catalogue.error, same(store.saveFailure));
      expect(await catalogue.readTokens(), contains('RM'));
    },
  );

  test(
    'switching connections never uses the previous account catalogue',
    () async {
      await catalogue.load(forceRefresh: true);
      gateway.connection = 'server-account-b';
      gateway.failure = StateError('offline');
      expect(await catalogue.readTokens(), isEmpty);
      await catalogue.load(refreshIfStale: true);
      expect(catalogue.snapshot, isNull);
      expect(catalogue.error, isNotNull);
      expect(store.snapshots.keys, <String>['server-account-a']);
    },
  );

  test(
    'connection changes during fetch cannot publish another account snapshot',
    () async {
      final Completer<void> pending = Completer<void>();
      gateway.pending = pending.future;
      final Future<void> loading = catalogue.load(forceRefresh: true);
      await Future<void>.delayed(Duration.zero);
      gateway.connection = 'server-account-b';
      pending.complete();
      await loading;
      expect(catalogue.error, isNotNull);
      expect(catalogue.snapshot, isNull);
      expect(store.snapshots, isEmpty);
    },
  );

  test(
    'overlapping refreshes are coalesced and background reads never fetch',
    () async {
      final Completer<void> pending = Completer<void>();
      gateway.pending = pending.future;
      final Future<void> first = catalogue.load(forceRefresh: true);
      final Future<void> second = catalogue.load(forceRefresh: true);
      await Future<void>.delayed(Duration.zero);
      expect(gateway.fetchCount, 1);
      pending.complete();
      await Future.wait(<Future<void>>[first, second]);
      await catalogue.readTokens();
      expect(gateway.fetchCount, 1);
    },
  );
}
