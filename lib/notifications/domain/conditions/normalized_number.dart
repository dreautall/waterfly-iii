String? normalizeNumber(String value) => _normalizeNumber(value);

enum TransactionAmountNumberFormat {
  automatic,
  decimalPoint,
  decimalComma,
  noDecimal,
}

String? normalizeTransactionAmount(
  String value, {
  TransactionAmountNumberFormat format =
      TransactionAmountNumberFormat.automatic,
}) => _normalizeNumber(
  value,
  singleSeparatorAsDecimal: format == TransactionAmountNumberFormat.automatic,
  amountFormat: format,
);

String? _normalizeNumber(
  String value, {
  bool singleSeparatorAsDecimal = false,
  TransactionAmountNumberFormat? amountFormat,
}) {
  String normalized = value.trim().replaceAll(RegExp(r"[\s\u00a0\u202f']"), '');
  if (!RegExp(r'^[+-]?(?:\d+(?:[.,]\d+)*|[.,]\d+)$').hasMatch(normalized)) {
    return null;
  }

  String sign = '';
  if (normalized.startsWith('+') || normalized.startsWith('-')) {
    sign = normalized[0];
    normalized = normalized.substring(1);
  }

  if (amountFormat != null &&
      amountFormat != TransactionAmountNumberFormat.automatic) {
    final String? formatted = _normalizeWithAmountFormat(
      normalized,
      amountFormat,
    );
    if (formatted == null) return null;
    normalized = formatted;
  } else {
    final int lastComma = normalized.lastIndexOf(',');
    final int lastPeriod = normalized.lastIndexOf('.');
    if (lastComma != -1 && lastPeriod != -1) {
      final int decimalSeparator = lastComma > lastPeriod
          ? lastComma
          : lastPeriod;
      final String integer = normalized
          .substring(0, decimalSeparator)
          .replaceAll(RegExp(r'[.,]'), '');
      final String fraction = normalized.substring(decimalSeparator + 1);
      normalized = '$integer.$fraction';
    } else {
      final String separator = lastComma != -1 ? ',' : '.';
      if (lastComma != -1 || lastPeriod != -1) {
        final List<String> groups = normalized.split(separator);
        final bool usesGrouping =
            groups.length > (singleSeparatorAsDecimal ? 2 : 1) &&
            groups.first.isNotEmpty &&
            groups.skip(1).every((String group) => group.length == 3);
        if (usesGrouping) {
          normalized = groups.join();
        } else {
          normalized =
              '${groups.take(groups.length - 1).join()}.${groups.last}';
        }
      }
    }
  }

  final String canonical = '$sign$normalized';
  final num? parsed = num.tryParse(canonical);
  return parsed == null || !parsed.isFinite ? null : canonical;
}

String? _normalizeWithAmountFormat(
  String value,
  TransactionAmountNumberFormat format,
) {
  if (format == TransactionAmountNumberFormat.noDecimal) {
    if (!RegExp(
      r'^(?:\d+|\d{1,3}(?:,\d{3})+|\d{1,3}(?:\.\d{3})+)$',
    ).hasMatch(value)) {
      return null;
    }
    return value.replaceAll(RegExp(r'[.,]'), '');
  }

  final String decimalSeparator =
      format == TransactionAmountNumberFormat.decimalPoint ? '.' : ',';
  final String groupingSeparator = decimalSeparator == '.' ? ',' : '.';
  final int decimalIndex = value.indexOf(decimalSeparator);
  if (decimalIndex != value.lastIndexOf(decimalSeparator)) return null;

  final String integer = decimalIndex == -1
      ? value
      : value.substring(0, decimalIndex);
  final String fraction = decimalIndex == -1
      ? ''
      : value.substring(decimalIndex + 1);
  if (fraction.isEmpty && decimalIndex != -1) return null;
  if (integer.isEmpty && fraction.isEmpty) return null;
  if (integer.contains(groupingSeparator) &&
      !RegExp(
        '^\\d{1,3}(?:${RegExp.escape(groupingSeparator)}\\d{3})+\$',
      ).hasMatch(integer)) {
    return null;
  }
  if (fraction.contains(groupingSeparator) ||
      !RegExp(r'^\d*$').hasMatch(fraction)) {
    return null;
  }

  final String normalizedInteger = integer.replaceAll(groupingSeparator, '');
  return decimalIndex == -1
      ? normalizedInteger
      : '${normalizedInteger.isEmpty ? '0' : normalizedInteger}.$fraction';
}

num? parseNormalizedNumber(String value) {
  final String? normalized = normalizeNumber(value);
  return normalized == null ? null : num.tryParse(normalized);
}

num? parseNormalizedTransactionAmount(String value) {
  final String? normalized = normalizeTransactionAmount(value);
  return normalized == null ? null : num.tryParse(normalized);
}
