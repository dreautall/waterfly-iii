import 'dart:async';
import 'package:logging/logging.dart';
import 'package:waterflyiii/notifications/application/resources/firefly_currency_resolver.dart';

class NotificationCurrencySnapshot {
  NotificationCurrencySnapshot({
    required this.updatedAt,
    required List<FireflyCurrency> currencies,
  }) : currencies = List<FireflyCurrency>.unmodifiable(currencies);

  final DateTime updatedAt;
  final List<FireflyCurrency> currencies;

  List<String> get tokens => currencies
      .where((FireflyCurrency currency) => currency.enabled)
      .expand(
        (FireflyCurrency currency) => <String>[currency.code, currency.symbol],
      )
      .map((String token) => token.trim())
      .where((String token) => token.isNotEmpty)
      .toSet()
      .toList();
}

abstract interface class NotificationCurrencyCatalogueStore {
  Future<NotificationCurrencySnapshot?> load(String connection);
  Future<void> save(String connection, NotificationCurrencySnapshot snapshot);
}

abstract interface class NotificationCurrencyCatalogueGateway {
  Future<String> connectionKey();
  Future<List<FireflyCurrency>> fetch({Future<void>? abortTrigger});
}

class NotificationCurrencyCatalogue {
  NotificationCurrencyCatalogue({
    required this.gateway,
    required this.store,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final NotificationCurrencyCatalogueGateway gateway;
  final NotificationCurrencyCatalogueStore store;
  final DateTime Function() _clock;
  static final Logger _log = Logger('Notifications.CurrencyCatalogue');
  NotificationCurrencySnapshot? snapshot;
  Object? error;
  bool isLoading = false;
  String? _connection;
  DateTime? _retryAfter;
  Future<void>? _pending;
  bool _disposed = false;
  final StreamController<void> _changes = StreamController<void>.broadcast();
  Stream<void> get changes => _changes.stream;

  Future<List<String>> readTokens() async {
    final String connection = await gateway.connectionKey();
    final NotificationCurrencySnapshot? saved = await store.load(connection);
    if (await gateway.connectionKey() != connection) {
      throw StateError(
        'The Firefly connection changed while loading currencies.',
      );
    }
    return saved?.tokens ?? <String>[];
  }

  Future<List<String>> ensureTokens() async {
    await load(refreshIfMissing: true);
    final NotificationCurrencySnapshot? current = snapshot;
    if (current == null) {
      throw error ??
          StateError('No saved notification currencies are available.');
    }
    if (await gateway.connectionKey() != _connection) {
      throw StateError(
        'The Firefly connection changed while loading currencies.',
      );
    }
    return current.tokens;
  }

  Future<void> load({
    bool refreshIfStale = false,
    bool forceRefresh = false,
    bool refreshIfMissing = false,
  }) {
    final Future<void>? pending = _pending;
    if (pending != null) return pending;
    final Future<void> operation = _load(
      refreshIfStale: refreshIfStale,
      forceRefresh: forceRefresh,
      refreshIfMissing: refreshIfMissing,
    );
    _pending = operation;
    return operation.whenComplete(() => _pending = null);
  }

  Future<void> _load({
    required bool refreshIfStale,
    required bool forceRefresh,
    required bool refreshIfMissing,
  }) async {
    isLoading = true;
    final Object? previousError = error;
    error = null;
    _notify();
    bool connectionLoaded = false;
    try {
      final String connection = await gateway.connectionKey();
      connectionLoaded = true;
      if (_connection != connection) {
        snapshot = null;
        _connection = connection;
        _retryAfter = null;
      }
      bool unreadable = false;
      try {
        snapshot = await store.load(connection);
      } catch (failure, stackTrace) {
        if (!forceRefresh && !refreshIfMissing) rethrow;
        unreadable = true;
        _log.warning(
          'Could not read the saved currency catalogue; fetching a replacement.',
          failure,
          stackTrace,
        );
      }
      _notify();
      if (!forceRefresh &&
          !(refreshIfMissing && (snapshot == null || unreadable)) &&
          !(refreshIfStale &&
              (snapshot == null ||
                  _clock().difference(snapshot!.updatedAt) >=
                      const Duration(hours: 24)))) {
        return;
      }
      if (!forceRefresh &&
          !refreshIfStale &&
          _retryAfter != null &&
          _clock().isBefore(_retryAfter!)) {
        error = previousError;
        return;
      }
      _retryAfter = _clock().add(const Duration(minutes: 5));
      final Completer<void> abort = Completer<void>();
      final List<FireflyCurrency> currencies;
      try {
        currencies = await gateway
            .fetch(abortTrigger: abort.future)
            .timeout(
              const Duration(seconds: 30),
              onTimeout: () {
                abort.complete();
                throw TimeoutException(
                  'Notification currency refresh exceeded 30 seconds.',
                  const Duration(seconds: 30),
                );
              },
            );
      } finally {
        if (!abort.isCompleted) abort.complete();
      }
      if (await gateway.connectionKey() != connection) {
        snapshot = null;
        throw StateError(
          'The Firefly connection changed during currency refresh.',
        );
      }
      final NotificationCurrencySnapshot refreshed =
          NotificationCurrencySnapshot(
            updatedAt: _clock().toUtc(),
            currencies: currencies,
          );
      await store.save(connection, refreshed);
      if (await gateway.connectionKey() != connection) {
        snapshot = null;
        throw StateError(
          'The Firefly connection changed while saving currencies.',
        );
      }
      snapshot = refreshed;
      _retryAfter = null;
    } catch (failure, stackTrace) {
      if (!connectionLoaded) snapshot = null;
      error = failure;
      _log.warning(
        'Could not load notification currencies.',
        failure,
        stackTrace,
      );
    } finally {
      isLoading = false;
      _notify();
    }
  }

  void _notify() {
    if (!_disposed) _changes.add(null);
  }

  void dispose() {
    _disposed = true;
    unawaited(_changes.close());
  }
}
