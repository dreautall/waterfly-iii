import 'package:flutter_test/flutter_test.dart';
import 'package:waterflyiii/notifications/domain/definitions/notification_context.dart';
import 'package:waterflyiii/notifications/domain/extractors/reg_exp_definition.dart';
import 'package:waterflyiii/notifications/domain/extractors/reg_exp_evaluation_result.dart';

void main() {
  group('RegExpDefinition evaluation', () {
    test('preserves customized predefined extractor patterns', () {
      final RegExpDefinition definition =
          RegExpDefinition.fromJson(<String, dynamic>{
            'id': 'currency',
            'name': 'Currency',
            'source': r'old currency regex',
            'type': RegExpDefinitionType.predefined.index,
            'predefinedType': PredefinedRegExpDefinition.currency.name,
          });

      expect(definition.regExpSource, r'old currency regex');
    });

    test('preserves the legacy predefined amount and currency pattern', () {
      final RegExpDefinition
      definition = RegExpDefinition.fromJson(<String, dynamic>{
        'id': 'legacy-currency',
        'name': 'Amount and currency',
        'source':
            r'(?:^|\s)(?<preCurrency>(?:[^\r\n\t\f\v 0-9]){0,3})\s*(?<amount>\d[.,\s\d]+(?:[.,]\d+)?)\s*(?<postCurrency>(?:[^\r\n\t\f\v 0-9]){0,3})(?:$|\s)',
        'type': RegExpDefinitionType.predefined.index,
      });
      final NotificationContext context = NotificationContext(
        title: '',
        body: 'Paid EUR 12.50 CAD',
        receivedAt: DateTime(2026, 8, 31),
      );

      final RegExpEvaluationResult result = definition.evaluate(context);

      expect(result.capturesFor('amount'), <String>['12.50 ']);
      expect(result.capturesFor('preCurrency'), <String>['EUR']);
      expect(result.capturesFor('postCurrency'), <String>['CAD']);
    });

    test(
      'predefined extractors capture their corresponding notification fields',
      () {
        final NotificationContext context = NotificationContext(
          title: 'Card payment',
          body: 'Paid EUR 12.50 CAD at Market',
          receivedAt: DateTime(2026, 8, 31, 12, 30),
        );

        expect(
          RegExpDefinition.createPredefinedRegExpDefinition(
            PredefinedRegExpDefinition.notificationTitle,
          ).evaluate(context).capturesFor('title'),
          <String>['Card payment'],
        );
        expect(
          RegExpDefinition.createPredefinedRegExpDefinition(
            PredefinedRegExpDefinition.notificationMessage,
          ).evaluate(context).capturesFor('message'),
          <String>['Paid EUR 12.50 CAD at Market'],
        );
        expect(
          RegExpDefinition.createPredefinedRegExpDefinition(
            PredefinedRegExpDefinition.amount,
            currencyTokens: const <String>['EUR', 'CAD'],
          ).evaluate(context).capturesFor('amount'),
          <String>['12.50'],
        );
        expect(
          RegExpDefinition.createPredefinedRegExpDefinition(
            PredefinedRegExpDefinition.amount,
          ).evaluate(context).matches.single.group(0)?.trim(),
          'EUR 12.50 CAD',
        );
        expect(
          RegExpDefinition.createPredefinedRegExpDefinition(
            PredefinedRegExpDefinition.currency,
            currencyTokens: const <String>['EUR', 'CAD'],
          ).evaluate(context).capturesFor('preCurrency'),
          <String>['EUR'],
        );
        expect(
          RegExpDefinition.createPredefinedRegExpDefinition(
            PredefinedRegExpDefinition.currency,
          ).evaluate(context).capturesFor('postCurrency'),
          <String>['CAD'],
        );
        expect(
          RegExpDefinition.createPredefinedRegExpDefinition(
            PredefinedRegExpDefinition.notificationDate,
          ).evaluate(context).capturesFor('date'),
          <String>['2026-08-31T12:30:00.000'],
        );
      },
    );

    test(
      'currency extractor captures valid prefix and suffix in one match',
      () {
        final NotificationContext context = NotificationContext(
          title: 'Card payment',
          body: r'Paid $ 4.99 CAD from account 9999 at VENDOR.',
          receivedAt: DateTime(2026, 8, 31),
        );

        final RegExpEvaluationResult result =
            RegExpDefinition.createPredefinedRegExpDefinition(
              PredefinedRegExpDefinition.currency,
            ).evaluate(context);

        expect(result.matches, hasLength(1));
        expect(result.matches.single.group(0)?.trim(), r'$ 4.99 CAD');
        expect(result.capturesFor('preCurrency'), <String>[r'$']);
        expect(result.capturesFor('postCurrency'), <String>['CAD']);
      },
    );

    test('currency extractor excludes trailing sentence punctuation', () {
      final NotificationContext context = NotificationContext(
        title: 'Card payment',
        body: r'A purchase of $4.99 CAD was made at VENDOR $9.00.',
        receivedAt: DateTime(2026, 8, 31),
      );

      final RegExpEvaluationResult result =
          RegExpDefinition.createPredefinedRegExpDefinition(
            PredefinedRegExpDefinition.currency,
          ).evaluate(context);

      expect(
        result.matches.map((RegExpMatch match) => match.group(0)?.trim()),
        <String?>[r'$4.99 CAD', r'$9.00'],
      );
      expect(result.capturesFor('postCurrency'), <String>['CAD']);
    });

    test(
      'extracts the ringgit transfer without account or reference numbers',
      () {
        final NotificationContext context = NotificationContext(
          title: 'Transfer',
          body:
              "You've transferred RM 1,000.00 to NAME of RECIPIENT's "
              'eWALLET account ending ****1234. REF: 12345678',
          receivedAt: DateTime(2026, 12, 11),
        );
        final RegExpEvaluationResult amount =
            RegExpDefinition.createPredefinedRegExpDefinition(
              PredefinedRegExpDefinition.amount,
              currencyTokens: const <String>['MYR', 'RM'],
            ).evaluate(context);
        final RegExpEvaluationResult currency =
            RegExpDefinition.createPredefinedRegExpDefinition(
              PredefinedRegExpDefinition.currency,
              currencyTokens: const <String>['MYR', 'RM'],
            ).evaluate(context);

        expect(amount.matches, hasLength(1));
        expect(amount.capturesFor('amount'), <String>['1,000.00']);
        expect(currency.matches, hasLength(1));
        expect(currency.capturesFor('preCurrency'), <String>['RM']);
        expect(currency.capturesFor('postCurrency'), isEmpty);
      },
    );

    for (final String symbol in <String>['RM', 'Ft', 'kr']) {
      for (final bool prefix in <bool>[true, false]) {
        test('extracts $symbol as a ${prefix ? 'prefix' : 'suffix'}', () {
          final NotificationContext context = NotificationContext(
            title: 'Payment',
            body: prefix ? '$symbol 1,000.00' : '1,000.00 $symbol',
            receivedAt: DateTime(2026, 12, 11),
          );
          expect(
            RegExpDefinition.createPredefinedRegExpDefinition(
              PredefinedRegExpDefinition.amount,
              currencyTokens: <String>[symbol],
            ).evaluate(context).capturesFor('amount'),
            <String>['1,000.00'],
          );
          expect(
            RegExpDefinition.createPredefinedRegExpDefinition(
                  PredefinedRegExpDefinition.currency,
                  currencyTokens: <String>[symbol],
                )
                .evaluate(context)
                .capturesFor(prefix ? 'preCurrency' : 'postCurrency'),
            <String>[symbol],
          );
        });
      }
    }

    test('does not extract currency fragments or bare reference numbers', () {
      for (final String body in <String>[
        'TRANSFER 12345678',
        '12345678 ACCOUNT',
        'account ending ****1234. REF: 12345678',
        '12345678',
        'account 9999 at VENDOR',
      ]) {
        final NotificationContext context = NotificationContext(
          title: 'Reference',
          body: body,
          receivedAt: DateTime(2026, 12, 11),
        );
        for (final PredefinedRegExpDefinition type
            in <PredefinedRegExpDefinition>[
              PredefinedRegExpDefinition.amount,
              PredefinedRegExpDefinition.currency,
            ]) {
          expect(
            RegExpDefinition.createPredefinedRegExpDefinition(
              type,
              currencyTokens: const <String>['RM', 'Ft', 'kr'],
            ).evaluate(context).hasMatches,
            isFalse,
            reason: '$type: $body',
          );
        }
      }
    });

    test(
      'catalogue matching escapes custom symbols and prefers longest tokens',
      () {
        final NotificationContext context = NotificationContext(
          title: 'Payment',
          body: r'Paid US$12.50 CAD from account 9999 at VENDOR. Then C++ 4.00',
          receivedAt: DateTime(2026, 12, 11),
        );
        final RegExpDefinition currency =
            RegExpDefinition.createPredefinedRegExpDefinition(
              PredefinedRegExpDefinition.currency,
              currencyTokens: const <String>[r'$', r'US$', 'CAD', 'C++'],
            );
        final RegExpEvaluationResult result = currency.evaluate(context);
        expect(result.matches, hasLength(2));
        expect(result.capturesFor('preCurrency'), <String>[r'US$', 'C++']);
        expect(result.capturesFor('postCurrency'), <String>['CAD']);
      },
    );

    for (final PredefinedRegExpDefinition type in <PredefinedRegExpDefinition>[
      PredefinedRegExpDefinition.amount,
      PredefinedRegExpDefinition.currency,
    ]) {
      test(
        '$type suggests unknown markers without changing no-match behavior',
        () {
          final RegExpDefinition extractor =
              RegExpDefinition.createPredefinedRegExpDefinition(
                type,
                currencyTokens: const <String>['USD', r'$'],
              );
          for (final MapEntry<String, String> example in <String, String>{
            'Transferred RM 1,000.00 to account ****1234. REF: 12345678': 'RM',
            'Paid 12.50 Ft': 'Ft',
            'Paid CAD12.50': 'CAD',
            'Paid 12,50kr': 'kr',
            'A purchase of CA 5690 was made.': 'CA',
            'A purchase of 5690 CA was made.': 'CA',
            'Paid CA5690': 'CA',
            'Paid CA 5690.0': 'CA',
            'Paid CA 5690.0000': 'CA',
            'Paid 5690 Ft': 'Ft',
            'AB 1234': 'AB',
            'Paid \u20ac42': '\u20ac',
            r'Paid US$12.50': r'US$',
          }.entries) {
            final RegExpEvaluationResult result = extractor.evaluate(
              NotificationContext(
                title: '',
                body: example.key,
                receivedAt: DateTime(2026, 12, 11),
              ),
            );
            expect(result.possibleCurrencyMarkers, <String>[
              example.value,
            ], reason: example.key);
            expect(result.hasMatches, isFalse);
            expect(result.matches, isEmpty);
            expect(result.namedCaptures, isEmpty);
            expect(result.hasEvaluationFailure, isFalse);
            expect(result.error, isNull);
          }
        },
      );

      test('$type does not diagnose currency from ordinary numeric text', () {
        final RegExpDefinition extractor =
            RegExpDefinition.createPredefinedRegExpDefinition(
              type,
              currencyTokens: const <String>['USD', r'$'],
            );
        for (final String body in <String>[
          '12345678',
          '1234.56',
          'account ending ****1234. REF: 12345678',
          'REF: 12.50',
          'PIN 1234',
          'PIN1234',
          'REF 5690',
          'REF5690',
          '5690 REF',
          'ID 5690',
          'OTP 5690',
          'CVV 569',
          'CVC 569',
          'NO 5690',
          'NR 5690',
          'at 10.30 AM',
          '10.30PM',
          'Tax 5690',
          'Fee 5690',
          'at 5690',
          'to 5690',
          'TRANSFER 1,000.00',
          'Paid 12.50 at a shop',
          'Tax 12.50',
          'Fee 1,000.00',
          'Pay 12.50',
          'at 12.50',
          'to 1,000.00',
          'ID: 1,000.00',
          '2026-12-11 12:30',
          'version 12.50.1',
          'rate 12.50%',
          'RM\n12.50',
        ]) {
          final RegExpEvaluationResult result = extractor.evaluate(
            NotificationContext(
              title: '',
              body: body,
              receivedAt: DateTime(2026, 12, 11),
            ),
          );
          expect(result.hasMatches, isFalse, reason: body);
          expect(result.possibleCurrencyMarkers, isEmpty, reason: body);
        }
      });
    }

    test(
      'currency hints are limited to bound pristine presets with no matches',
      () {
        final RegExpDefinition preset =
            RegExpDefinition.createPredefinedRegExpDefinition(
              PredefinedRegExpDefinition.currency,
              currencyTokens: const <String>['USD', r'$'],
            );
        final NotificationContext context = NotificationContext(
          title: '',
          body: 'Paid RM 12.50',
          receivedAt: DateTime(2026, 12, 11),
        );
        for (final RegExpDefinition extractor in <RegExpDefinition>[
          preset.copyWith(source: r'(?<currency>EUR)'),
          RegExpDefinition.createCustomRegExpDefinition('Currency', r'EUR'),
          RegExpDefinition.createPredefinedRegExpDefinition(
            PredefinedRegExpDefinition.currency,
          ),
          preset.copyWith(currencyTokens: const <String>[]),
        ]) {
          expect(extractor.evaluate(context).possibleCurrencyMarkers, isEmpty);
        }
        expect(
          preset
              .evaluate(
                NotificationContext(
                  title: '',
                  body: 'Paid USD 12.50 and RM 2.50',
                  receivedAt: DateTime(2026, 12, 11),
                ),
              )
              .possibleCurrencyMarkers,
          isEmpty,
        );
      },
    );

    test('currency hints retain distinct markers without duplicates', () {
      final RegExpEvaluationResult result =
          RegExpDefinition.createPredefinedRegExpDefinition(
            PredefinedRegExpDefinition.amount,
            currencyTokens: const <String>['USD'],
          ).evaluate(
            NotificationContext(
              title: '',
              body: 'Paid RM 12.50 and RM 2.50 and 1,000.00 Ft',
              receivedAt: DateTime(2026, 12, 11),
            ),
          );
      expect(result.possibleCurrencyMarkers, <String>['RM', 'Ft']);
    });

    test(
      'missing enabled currencies produce an actionable evaluation failure',
      () {
        final RegExpDefinition amount =
            RegExpDefinition.createPredefinedRegExpDefinition(
              PredefinedRegExpDefinition.amount,
              currencyTokens: const <String>[],
            );
        final RegExpEvaluationResult result = amount.evaluate(
          NotificationContext(
            title: 'Payment',
            body: 'RM 1,000.00',
            receivedAt: DateTime(2026, 12, 11),
          ),
        );
        expect(
          result.failure,
          RegExpEvaluationFailure.currencyCatalogueUnavailable,
        );
        expect(result.error, contains('Recognized currencies'));
      },
    );

    test('binds only pristine presets without persisting catalogue patterns', () {
      const Map<PredefinedRegExpDefinition, String>
      previous = <PredefinedRegExpDefinition, String>{
        PredefinedRegExpDefinition.amount:
            r'(?:^|\s)(?=(?:(?:[A-Z]{3}|[A-Z]{0,2}[^\w\s\d.,]{1,3})\s*\d|\d(?:[.,\s\d]*\d)?\s*(?:[A-Z]{3}|[A-Z]{0,2}[^\w\s\d.,]{1,3})(?=$|\s|[.,])))(?:(?:[A-Z]{3}|[A-Z]{0,2}[^\w\s\d.,]{1,3})\s*)?(?<amount>\d(?:[.,\s\d]*\d)?)(?:\s*(?:[A-Z]{3}|[A-Z]{0,2}[^\w\s\d.,]{1,3}))?(?=$|\s|[.,])',
        PredefinedRegExpDefinition.currency:
            r'(?:^|\s)(?=(?:(?:[A-Z]{3}|[^\w\s\d.,]{1,3})\s*\d|\d(?:[.,\s\d]*\d)?\s*(?:[A-Z]{3}|[^\w\s\d.,]{1,3})(?=$|\s|[.,])))(?<preCurrency>(?:[A-Z]{3}|[^\w\s\d.,]{1,3})?)\s*\d(?:[.,\s\d]*\d)?\s*(?<postCurrency>(?:[A-Z]{3}|[^\w\s\d.,]{1,3})?)(?=$|\s|[.,])',
      };
      for (final MapEntry<PredefinedRegExpDefinition, String> entry
          in previous.entries) {
        final Map<String, dynamic> saved =
            RegExpDefinition.createPredefinedRegExpDefinition(
              entry.key,
              isRequiredForMatch: true,
            ).toJson()..['source'] = entry.value;
        final RegExpDefinition restored = RegExpDefinition.fromJson(
          saved,
        ).copyWith(currencyTokens: const <String>['RM']);
        expect(restored.id, saved['id']);
        expect(restored.isRequiredForMatch, isTrue);
        expect(restored.regExpSource, entry.key.source);
        expect(restored.evaluationSource, isNot(entry.value));
        expect(restored.toJson(), saved);
        expect(
          RegExpDefinition.fromJson(restored.toJson()).regExpSource,
          entry.key.source,
        );

        saved['source'] = '${entry.value} ';
        expect(
          RegExpDefinition.fromJson(
            saved,
          ).copyWith(currencyTokens: const <String>['RM']).evaluationSource,
          saved['source'],
        );
        saved['source'] = entry.value;
        saved['type'] = RegExpDefinitionType.custom.index;
        expect(
          RegExpDefinition.fromJson(
            saved,
          ).copyWith(currencyTokens: const <String>['RM']).evaluationSource,
          entry.value,
        );
        saved['type'] = RegExpDefinitionType.predefined.index;
        saved.remove('predefinedType');
        expect(
          RegExpDefinition.fromJson(
            saved,
          ).copyWith(currencyTokens: const <String>['RM']).evaluationSource,
          entry.value,
        );
      }
    });

    // Verifies named and positional captures are both available so migrated
    // legacy patterns and new named-capture definitions share one evaluator.
    test('returns named captures from a notification context', () {
      final RegExpDefinition definition =
          RegExpDefinition.createCustomRegExpDefinition(
            'Payment amount',
            r'Paid (?<amount>\d+\.\d{2}) (?<currency>[A-Z]{3})',
          );
      final NotificationContext context = NotificationContext(
        applicationId: 'com.example.bank',
        applicationName: 'Example Bank',
        title: 'Card payment',
        body: 'Paid 12.50 CAD at Market',
        receivedAt: DateTime(2026, 8, 27),
      );

      final RegExpEvaluationResult result = definition.evaluate(context);

      expect(result.hasMatches, isTrue);
      expect(result.isPatternValid, isTrue);
      expect(result.capturesFor('amount'), <String>['12.50']);
      expect(result.capturesFor('currency'), <String>['CAD']);
      expect(result.capturesForIndex(1), <String>['12.50']);
    });

    // Distinguishes normal no-match input from invalid configuration so only
    // the latter needs a diagnostics alert.
    test('returns no matches for a valid pattern that does not match', () {
      final RegExpDefinition definition =
          RegExpDefinition.createCustomRegExpDefinition(
            'Payment amount',
            r'Paid (?<amount>\d+)',
          );
      final NotificationContext context = NotificationContext(
        title: 'Card payment',
        body: 'No payment details',
        receivedAt: DateTime(2026, 8, 27),
      );

      final RegExpEvaluationResult result = definition.evaluate(context);

      expect(result.hasMatches, isFalse);
      expect(result.isPatternValid, isTrue);
      expect(result.namedCaptures, isEmpty);
    });

    // Ensures a malformed user pattern becomes structured evaluation data and
    // cannot crash notification handling on the listener callback.
    test('reports an invalid custom pattern without throwing', () {
      final RegExpDefinition definition =
          RegExpDefinition.createCustomRegExpDefinition('Broken pattern', '[');
      final NotificationContext context = NotificationContext(
        title: 'Card payment',
        body: 'Paid 12.50 CAD',
        receivedAt: DateTime(2026, 8, 27),
      );

      final RegExpEvaluationResult result = definition.evaluate(context);

      expect(result.hasMatches, isFalse);
      expect(result.isPatternValid, isFalse);
      expect(result.error, isNotNull);
    });
  });
}
