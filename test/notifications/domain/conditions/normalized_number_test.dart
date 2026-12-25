import 'package:flutter_test/flutter_test.dart';
import 'package:waterflyiii/notifications/domain/conditions/normalized_number.dart';

void main() {
  group('normalizeTransactionAmount', () {
    test('preserves a single separator as a decimal separator', () {
      expect(normalizeTransactionAmount('0.001'), '0.001');
      expect(normalizeTransactionAmount('1.234'), '1.234');
      expect(normalizeTransactionAmount('12,345'), '12.345');
    });

    test('normalizes unambiguous grouped numbers', () {
      expect(normalizeTransactionAmount('1.000,00'), '1000.00');
      expect(normalizeTransactionAmount('1,234.56'), '1234.56');
      expect(normalizeTransactionAmount('1,000,000'), '1000000');
      expect(normalizeTransactionAmount("1'000.00"), '1000.00');
      expect(normalizeTransactionAmount('1 000,00'), '1000.00');
    });

    test('supports an explicitly configured decimal point', () {
      expect(
        normalizeTransactionAmount(
          '46,000',
          format: TransactionAmountNumberFormat.decimalPoint,
        ),
        '46000',
      );
      expect(
        normalizeTransactionAmount(
          '1,234.56',
          format: TransactionAmountNumberFormat.decimalPoint,
        ),
        '1234.56',
      );
    });

    test('supports an explicitly configured decimal comma', () {
      expect(
        normalizeTransactionAmount(
          '1.234,56',
          format: TransactionAmountNumberFormat.decimalComma,
        ),
        '1234.56',
      );
      expect(
        normalizeTransactionAmount(
          '1,234.56',
          format: TransactionAmountNumberFormat.decimalComma,
        ),
        isNull,
      );
    });

    test('supports explicitly grouped whole numbers', () {
      expect(
        normalizeTransactionAmount(
          '46,000',
          format: TransactionAmountNumberFormat.noDecimal,
        ),
        '46000',
      );
      expect(
        normalizeTransactionAmount(
          '1,234,567',
          format: TransactionAmountNumberFormat.noDecimal,
        ),
        '1234567',
      );
      expect(
        normalizeTransactionAmount(
          '46,00',
          format: TransactionAmountNumberFormat.noDecimal,
        ),
        isNull,
      );
    });
  });
}
