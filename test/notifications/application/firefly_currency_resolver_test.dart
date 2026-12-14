import 'package:flutter_test/flutter_test.dart';
import 'package:waterflyiii/notifications/application/resources/firefly_currency_resolver.dart';
import 'package:waterflyiii/notifications/domain/definitions/notification_context.dart';
import 'package:waterflyiii/notifications/domain/extractors/reg_exp_definition.dart';

class _CurrencyGateway implements FireflyCurrencyGateway {
  _CurrencyGateway(this.responses);

  final Map<String, List<FireflyCurrency>> responses;
  final List<String> queries = <String>[];

  @override
  Future<List<FireflyCurrency>> search(String query) async {
    queries.add(query);
    return responses[query] ?? const <FireflyCurrency>[];
  }
}

void main() {
  const FireflyCurrency usd = FireflyCurrency(
    id: '1',
    name: 'US dollar',
    code: 'USD',
    symbol: r'$',
  );
  const FireflyCurrency cad = FireflyCurrency(
    id: '2',
    name: 'Canadian dollar',
    code: 'CAD',
    symbol: r'$',
  );
  const FireflyCurrency prefixedCad = FireflyCurrency(
    id: '2',
    name: 'Canadian dollar',
    code: 'CAD',
    symbol: r'CA$',
  );
  const FireflyCurrency prefixedUsd = FireflyCurrency(
    id: '1',
    name: 'US dollar',
    code: 'USD',
    symbol: r'US$',
  );

  test('preserves editor search and exact-code fallback behavior', () async {
    final _CurrencyGateway gateway = _CurrencyGateway(
      <String, List<FireflyCurrency>>{
        'usd': const <FireflyCurrency>[],
        '': const <FireflyCurrency>[usd, cad],
      },
    );
    final FireflyCurrencyResolver resolver = FireflyCurrencyResolver(gateway);

    expect(await resolver.search('usd'), const <FireflyCurrency>[usd]);
    expect(gateway.queries, <String>['usd', '']);
  });

  test('resolves one exact ISO currency code from broad matches', () async {
    final FireflyCurrencyResolver resolver = FireflyCurrencyResolver(
      _CurrencyGateway(<String, List<FireflyCurrency>>{
        'USD': const <FireflyCurrency>[usd, cad],
      }),
    );

    expect(await resolver.resolveUnique('USD'), same(usd));
  });

  for (final bool autocompleteFindsSymbol in <bool>[true, false]) {
    test(
      'resolves an extracted three-letter symbol with autocomplete=$autocompleteFindsSymbol',
      () async {
        const FireflyCurrency ron = FireflyCurrency(
          id: 'ron',
          name: 'Romanian leu',
          code: 'RON',
          symbol: 'lei',
        );
        final _CurrencyGateway gateway = _CurrencyGateway(
          <String, List<FireflyCurrency>>{
            'lei': autocompleteFindsSymbol
                ? const <FireflyCurrency>[ron, usd]
                : const <FireflyCurrency>[],
            '': const <FireflyCurrency>[ron, usd],
          },
        );
        final RegExpDefinition extractor =
            RegExpDefinition.createPredefinedRegExpDefinition(
              PredefinedRegExpDefinition.currency,
              currencyTokens: const <String>['RON', 'lei'],
            );
        final String token = extractor
            .evaluate(
              NotificationContext(
                title: 'Card payment',
                body: 'Paid 12.50 lei',
                receivedAt: DateTime(2026, 12, 14),
              ),
            )
            .namedCaptures['postCurrency']!
            .single;

        final FireflyCurrencyResolution result = await FireflyCurrencyResolver(
          gateway,
        ).inspect(token);
        expect(result.status, FireflyCurrencyResolutionStatus.resolved);
        expect(result.currency, same(ron));
        expect(
          gateway.queries,
          autocompleteFindsSymbol ? <String>['lei'] : <String>['lei', ''],
        );
      },
    );
  }

  test(
    'does not prefer a code over another currency with that symbol',
    () async {
      const FireflyCurrency conflictingSymbol = FireflyCurrency(
        id: 'custom',
        name: 'Custom currency',
        code: 'CUS',
        symbol: 'USD',
      );
      final FireflyCurrencyResolver resolver = FireflyCurrencyResolver(
        _CurrencyGateway(<String, List<FireflyCurrency>>{
          'USD': const <FireflyCurrency>[usd, conflictingSymbol],
        }),
      );

      expect(
        (await resolver.inspect('USD')).status,
        FireflyCurrencyResolutionStatus.ambiguous,
      );
    },
  );

  test(
    'validates alphabetic symbols without treating surrounding prose as currency',
    () async {
      const FireflyCurrency myr = FireflyCurrency(
        id: '3',
        name: 'Malaysian ringgit',
        code: 'MYR',
        symbol: 'RM',
      );
      final FireflyCurrencyResolver resolver = FireflyCurrencyResolver(
        _CurrencyGateway(<String, List<FireflyCurrency>>{
          'RM': const <FireflyCurrency>[myr, usd],
          'to': const <FireflyCurrency>[myr],
        }),
      );
      expect(await resolver.resolveUnique('RM'), same(myr));
      expect(
        (await resolver.inspect('to')).status,
        FireflyCurrencyResolutionStatus.unavailable,
      );
    },
  );

  test(
    'rejects shared alphabetic symbols instead of choosing a currency',
    () async {
      const FireflyCurrency sek = FireflyCurrency(
        id: '4',
        name: 'Swedish krona',
        code: 'SEK',
        symbol: 'kr',
      );
      const FireflyCurrency nok = FireflyCurrency(
        id: '5',
        name: 'Norwegian krone',
        code: 'NOK',
        symbol: 'kr',
      );
      final FireflyCurrencyResolver resolver = FireflyCurrencyResolver(
        _CurrencyGateway(<String, List<FireflyCurrency>>{
          'kr': const <FireflyCurrency>[sek, nok],
        }),
      );
      expect(
        (await resolver.inspect('kr')).status,
        FireflyCurrencyResolutionStatus.ambiguous,
      );
      expect(await resolver.resolveUnique('kr'), isNull);
    },
  );

  test('does not resolve an ambiguous currency symbol', () async {
    final FireflyCurrencyResolver resolver = FireflyCurrencyResolver(
      _CurrencyGateway(<String, List<FireflyCurrency>>{
        r'$': const <FireflyCurrency>[usd, cad],
      }),
    );

    expect(await resolver.resolveUnique(r'$'), isNull);
    expect(
      (await resolver.inspect(r'$')).status,
      FireflyCurrencyResolutionStatus.ambiguous,
    );
  });

  test('resolves only the exact currency symbol from broad matches', () async {
    final FireflyCurrencyResolver resolver = FireflyCurrencyResolver(
      _CurrencyGateway(<String, List<FireflyCurrency>>{
        r'$': const <FireflyCurrency>[prefixedCad, usd],
      }),
    );

    expect(await resolver.resolveUnique(r'$'), same(usd));
  });

  test('does not accept prefixed symbols for an exact symbol lookup', () async {
    final FireflyCurrencyResolver resolver = FireflyCurrencyResolver(
      _CurrencyGateway(<String, List<FireflyCurrency>>{
        r'$': const <FireflyCurrency>[prefixedCad, prefixedUsd],
      }),
    );

    expect(await resolver.resolveUnique(r'$'), isNull);
    expect(
      (await resolver.inspect(r'$')).status,
      FireflyCurrencyResolutionStatus.unavailable,
    );
  });

  test('does not accept a fuzzy result for an ISO code', () async {
    final FireflyCurrencyResolver resolver = FireflyCurrencyResolver(
      _CurrencyGateway(<String, List<FireflyCurrency>>{
        'USD': const <FireflyCurrency>[cad],
      }),
    );

    expect(await resolver.resolveUnique('USD'), isNull);
    expect(
      (await resolver.inspect('USD')).status,
      FireflyCurrencyResolutionStatus.unavailable,
    );
  });

  test('resolves a currency by its canonical identifier', () async {
    final FireflyCurrencyResolver resolver = FireflyCurrencyResolver(
      _CurrencyGateway(<String, List<FireflyCurrency>>{
        '': const <FireflyCurrency>[usd, cad],
      }),
    );

    expect(await resolver.resolveById('2'), same(cad));
  });

  test('reports an unavailable currency identifier', () async {
    final FireflyCurrencyResolver resolver = FireflyCurrencyResolver(
      _CurrencyGateway(<String, List<FireflyCurrency>>{
        '': const <FireflyCurrency>[usd],
      }),
    );

    await expectLater(
      resolver.resolveById('9'),
      throwsA(
        isA<FireflyCurrencyUnavailableException>().having(
          (FireflyCurrencyUnavailableException error) => error.id,
          'id',
          '9',
        ),
      ),
    );
  });
}
