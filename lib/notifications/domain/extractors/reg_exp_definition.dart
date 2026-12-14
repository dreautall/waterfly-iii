import 'package:waterflyiii/notifications/domain/definitions/notification_context.dart';
import 'package:waterflyiii/notifications/domain/definitions/notification_sample.dart';
import 'package:waterflyiii/notifications/domain/extractors/reg_exp_evaluation_result.dart';
import 'package:waterflyiii/notifications/domain/extractors/reg_exp_safety.dart';
import 'package:waterflyiii/notifications/domain/notification_id.dart';

enum RegExpDefinitionType { predefined, custom }

enum NotificationExtractorInput { title, body, receivedAt }

enum PredefinedRegExpDefinition {
  notificationTitle,
  notificationMessage,
  notificationDate,
  amount,
  currency,
}

const Map<PredefinedRegExpDefinition, String>
_currencyPatterns = <PredefinedRegExpDefinition, String>{
  PredefinedRegExpDefinition.amount:
      r'(?:^|\s)(?=(?:(?:[A-Z]{3}|[A-Z]{0,2}[^\w\s\d.,]{1,3})\s*\d|\d(?:[.,\s\d]*\d)?\s*(?:[A-Z]{3}|[A-Z]{0,2}[^\w\s\d.,]{1,3})(?=$|\s|[.,])))(?:(?:[A-Z]{3}|[A-Z]{0,2}[^\w\s\d.,]{1,3})\s*)?(?<amount>\d(?:[.,\s\d]*\d)?)(?:\s*(?:[A-Z]{3}|[A-Z]{0,2}[^\w\s\d.,]{1,3}))?(?=$|\s|[.,])',
  PredefinedRegExpDefinition.currency:
      r'(?:^|\s)(?=(?:(?:[A-Z]{3}|[^\w\s\d.,]{1,3})\s*\d|\d(?:[.,\s\d]*\d)?\s*(?:[A-Z]{3}|[^\w\s\d.,]{1,3})(?=$|\s|[.,])))(?<preCurrency>(?:[A-Z]{3}|[^\w\s\d.,]{1,3})?)\s*\d(?:[.,\s\d]*\d)?\s*(?<postCurrency>(?:[A-Z]{3}|[^\w\s\d.,]{1,3})?)(?=$|\s|[.,])',
};

extension PredefinedRegExpDefinitionDetails on PredefinedRegExpDefinition {
  String get displayName => switch (this) {
    PredefinedRegExpDefinition.notificationTitle => 'Notification title',
    PredefinedRegExpDefinition.notificationMessage => 'Notification message',
    PredefinedRegExpDefinition.notificationDate => 'Notification date and time',
    PredefinedRegExpDefinition.amount => 'Amount',
    PredefinedRegExpDefinition.currency => 'Currency',
  };

  NotificationExtractorInput get input => switch (this) {
    PredefinedRegExpDefinition.notificationTitle =>
      NotificationExtractorInput.title,
    PredefinedRegExpDefinition.notificationMessage =>
      NotificationExtractorInput.body,
    PredefinedRegExpDefinition.notificationDate =>
      NotificationExtractorInput.receivedAt,
    PredefinedRegExpDefinition.amount => NotificationExtractorInput.body,
    PredefinedRegExpDefinition.currency => NotificationExtractorInput.body,
  };

  String get source => switch (this) {
    PredefinedRegExpDefinition.notificationTitle => r'(?<title>[\s\S]+)',
    PredefinedRegExpDefinition.notificationMessage => r'(?<message>[\s\S]+)',
    PredefinedRegExpDefinition.notificationDate => r'(?<date>[\s\S]+)',
    PredefinedRegExpDefinition.amount =>
      _currencyPatterns[PredefinedRegExpDefinition.amount]!,
    PredefinedRegExpDefinition.currency =>
      _currencyPatterns[PredefinedRegExpDefinition.currency]!,
  };

  String get defaultDescription => switch (this) {
    PredefinedRegExpDefinition.notificationTitle =>
      'Makes the notification title available to rules.',
    PredefinedRegExpDefinition.notificationMessage =>
      'Makes the notification message available to rules.',
    PredefinedRegExpDefinition.notificationDate =>
      'Makes the notification date and time available to rules.',
    PredefinedRegExpDefinition.amount =>
      'Finds a transaction amount in the notification message.',
    PredefinedRegExpDefinition.currency =>
      'Finds a currency code or symbol in the notification message.',
  };
}

final String predefinedRegExp = PredefinedRegExpDefinition.amount.source;

class RegExpDefinition {
  static const int maximumCustomInputLength = 16 * 1024;
  static const String _possibleCurrencyMarker =
      r'(?:[A-Za-z]{0,2}\p{Sc}|[A-Z]{2,3}|[A-Z][a-z]|[a-z]{2,3})';
  static const String _diagnosticNumber =
      r'(?:\d{1,3}(?:[., \u00a0\u202f]\d{3})+(?:[.,]\d+)?|\d+(?:[.,]\d+)?)';
  static const Set<String> _nonCurrencyLabels = <String>{
    'ID',
    'PIN',
    'REF',
    'OTP',
    'CVV',
    'CVC',
    'NO',
    'NR',
    'AM',
    'PM',
  };
  static const String _markerGap = r'[ \t\u00a0\u202f]*';
  static final RegExp _currencySymbol = RegExp(r'\p{Sc}', unicode: true);
  static final List<RegExp> _possibleCurrencyAmounts = <RegExp>[
    RegExp(
      r'(?:^|\s)(?<marker>'
      '$_possibleCurrencyMarker)(?<gap>$_markerGap)'
      '$_diagnosticNumber'
      r'(?=$|\s|[.,!?;:)](?!\d))',
      unicode: true,
    ),
    RegExp(
      r'(?:^|\s)'
      '$_diagnosticNumber(?<gap>$_markerGap)'
      '(?<marker>$_possibleCurrencyMarker)'
      r'(?=$|\s|[.,!?;:)])',
      unicode: true,
    ),
  ];

  RegExpDefinition._(
    this.id,
    this.definitionName,
    this.description,
    this.regExpSource,
    this.type,
    this.isRequiredForMatch,
    this.predefinedType,
    this.sampleOverride,
    this.input, [
    this.currencyTokens,
  ]);

  static RegExpDefinition createPredefinedRegExpDefinition(
    PredefinedRegExpDefinition predefinedType, {
    String? description,
    bool isRequiredForMatch = false,
    NotificationSample? sampleOverride,
    NotificationExtractorInput? input,
    List<String>? currencyTokens,
  }) {
    return RegExpDefinition._(
      _newId(),
      predefinedType.displayName,
      description ?? predefinedType.defaultDescription,
      predefinedType.source,
      RegExpDefinitionType.predefined,
      isRequiredForMatch,
      predefinedType,
      sampleOverride,
      _resolveInput(predefinedType, input ?? predefinedType.input),
      currencyTokens,
    );
  }

  static RegExpDefinition createCustomRegExpDefinition(
    String name,
    String source, {
    String description = '',
    bool isRequiredForMatch = false,
    NotificationSample? sampleOverride,
    NotificationExtractorInput input = NotificationExtractorInput.body,
  }) {
    return RegExpDefinition._(
      _newId(),
      name,
      description,
      source,
      RegExpDefinitionType.custom,
      isRequiredForMatch,
      null,
      sampleOverride,
      input,
    );
  }

  final String id;
  final String definitionName;
  final String description;
  final String regExpSource;
  final RegExpDefinitionType type;
  final bool isRequiredForMatch;
  final PredefinedRegExpDefinition? predefinedType;
  final NotificationSample? sampleOverride;
  final NotificationExtractorInput input;
  final List<String>? currencyTokens;

  bool get usesCurrencyCatalogue =>
      !hasUserDefinedPattern && _currencyPatterns.containsKey(predefinedType);

  String get evaluationSource {
    final List<String>? tokens = currencyTokens;
    if (!usesCurrencyCatalogue || tokens == null) return regExpSource;
    final List<String> sorted =
        tokens.where((String token) => token.isNotEmpty).toSet().toList()
          ..sort((String a, String b) => b.length.compareTo(a.length));
    if (sorted.isEmpty) return r'(?!)';
    final String marker = '(?:${sorted.map(RegExp.escape).join('|')})';
    final String prefix = predefinedType == PredefinedRegExpDefinition.currency
        ? '(?:(?<preCurrency>$marker)'
              r'\s*)?'
        : '(?:$marker'
              r'\s*)?';
    final String suffix = predefinedType == PredefinedRegExpDefinition.currency
        ? r'(?:\s*'
              '(?<postCurrency>$marker))?'
        : r'(?:\s*'
              '$marker)?';
    final String amount = predefinedType == PredefinedRegExpDefinition.amount
        ? r'(?<amount>\d(?:[.,\s\d]*\d)?)'
        : r'\d(?:[.,\s\d]*\d)?';
    return r'(?:^|\s)'
        '(?=(?:$marker'
        r'\s*\d|\d(?:[.,\s\d]*\d)?\s*'
        '$marker'
        r'(?=$|\s|[.,])))'
        '$prefix$amount$suffix'
        r'(?=$|\s|[.,])';
  }

  bool get hasUserDefinedPattern =>
      type == RegExpDefinitionType.custom ||
      (predefinedType != null && regExpSource != predefinedType!.source);

  Set<RegExpSafetyIssue> get safetyIssues => hasUserDefinedPattern
      ? RegExpSafety.analyze(regExpSource)
      : const <RegExpSafetyIssue>{};

  RegExpDefinition copyWith({
    String? name,
    String? description,
    String? source,
    NotificationSample? sampleOverride,
    NotificationExtractorInput? input,
    List<String>? currencyTokens,
  }) {
    return RegExpDefinition._(
      id,
      name ?? definitionName,
      description ?? this.description,
      source ?? regExpSource,
      type,
      isRequiredForMatch,
      predefinedType,
      sampleOverride ?? this.sampleOverride,
      _resolveInput(predefinedType, input ?? this.input),
      currencyTokens ?? this.currencyTokens,
    );
  }

  RegExpDefinition withoutSampleOverride() => RegExpDefinition._(
    id,
    definitionName,
    description,
    regExpSource,
    type,
    isRequiredForMatch,
    predefinedType,
    null,
    input,
    currencyTokens,
  );

  RegExpEvaluationResult evaluate(NotificationContext context) {
    if (usesCurrencyCatalogue && (currencyTokens?.isEmpty ?? false)) {
      return const RegExpEvaluationResult(
        hasMatches: false,
        namedCaptures: <String, List<String>>{},
        error:
            'No enabled notification currencies are available. Open notification settings and refresh Recognized currencies.',
        failure: RegExpEvaluationFailure.currencyCatalogueUnavailable,
      );
    }
    if (regExpSource.isEmpty) {
      return const RegExpEvaluationResult(
        hasMatches: false,
        namedCaptures: <String, List<String>>{},
      );
    }

    final String extractorInput = _inputFor(context);
    if (hasUserDefinedPattern &&
        extractorInput.length > maximumCustomInputLength) {
      return const RegExpEvaluationResult(
        hasMatches: false,
        namedCaptures: <String, List<String>>{},
        error: 'Notification text is too long to evaluate safely.',
        failure: RegExpEvaluationFailure.inputTooLong,
      );
    }

    try {
      final List<RegExpMatch> matches = RegExp(
        evaluationSource,
      ).allMatches(extractorInput).toList();
      return RegExpEvaluationResult(
        hasMatches: matches.isNotEmpty,
        namedCaptures: _namedCaptures(matches),
        positionalCaptures: _positionalCaptures(matches),
        matches: matches,
        possibleCurrencyMarkers:
            matches.isEmpty && usesCurrencyCatalogue && currencyTokens != null
            ? _findPossibleCurrencyMarkers(extractorInput)
            : const <String>[],
      );
    } on FormatException catch (error) {
      return RegExpEvaluationResult(
        hasMatches: false,
        namedCaptures: const <String, List<String>>{},
        error: error.message,
        failure: RegExpEvaluationFailure.invalidPattern,
      );
    }
  }

  List<String> _findPossibleCurrencyMarkers(String input) {
    final Set<String> markers = <String>{};
    for (final RegExp pattern in _possibleCurrencyAmounts) {
      for (final RegExpMatch match in pattern.allMatches(input)) {
        final String marker = match.namedGroup('marker')!;
        if (currencyTokens!.contains(marker)) continue;
        if (!_currencySymbol.hasMatch(marker)) {
          if (_nonCurrencyLabels.contains(marker.toUpperCase())) continue;
          // Spaced lowercase words such as "at" and "to" are ordinary prose.
          if (marker == marker.toLowerCase() &&
              match.namedGroup('gap')!.isNotEmpty) {
            continue;
          }
        }
        markers.add(marker);
      }
    }
    return markers.toList();
  }

  String _inputFor(NotificationContext context) {
    return switch (input) {
      NotificationExtractorInput.title => context.title,
      NotificationExtractorInput.body => context.body,
      NotificationExtractorInput.receivedAt =>
        context.receivedAt.toIso8601String(),
    };
  }

  Map<String, List<String>> _namedCaptures(List<RegExpMatch> matches) {
    final Map<String, List<String>> captures = <String, List<String>>{};
    for (final RegExpMatch match in matches) {
      for (final String name in match.groupNames) {
        final String? value = match.namedGroup(name);
        if (value != null && value.isNotEmpty) {
          captures.putIfAbsent(name, () => <String>[]).add(value);
        }
      }
    }
    return captures;
  }

  Map<int, List<String>> _positionalCaptures(List<RegExpMatch> matches) {
    final Map<int, List<String>> captures = <int, List<String>>{};
    for (final RegExpMatch match in matches) {
      for (int index = 1; index <= match.groupCount; index += 1) {
        final String? value = match.group(index);
        if (value != null && value.isNotEmpty) {
          captures.putIfAbsent(index, () => <String>[]).add(value);
        }
      }
    }
    return captures;
  }

  factory RegExpDefinition.fromJson(Map<String, dynamic> json) {
    final RegExpDefinitionType type = RegExpDefinitionType.values.elementAt(
      json['type'] as int,
    );
    final PredefinedRegExpDefinition? predefinedType = _predefinedTypeFromJson(
      json,
    );
    final String source =
        json['source'] as String? ?? predefinedType?.source ?? '';
    return RegExpDefinition._(
      json['id'] as String? ?? _newId(),
      json['name'] as String,
      json['description'] as String? ??
          predefinedType?.defaultDescription ??
          '',
      source,
      type,
      json['isRequiredForMatch'] as bool? ?? false,
      predefinedType,
      switch (json['sampleOverride']) {
        final Map<String, dynamic> sample => NotificationSample.fromJson(
          sample,
        ),
        _ => null,
      },
      _inputFromJson(json, predefinedType),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'name': definitionName,
    if (description.isNotEmpty) 'description': description,
    'source': regExpSource,
    'type': type.index,
    'isRequiredForMatch': isRequiredForMatch,
    if (predefinedType != null) 'predefinedType': predefinedType!.name,
    if (sampleOverride != null) 'sampleOverride': sampleOverride!.toJson(),
    'input': input.name,
  };

  static PredefinedRegExpDefinition? _predefinedTypeFromJson(
    Map<String, dynamic> json,
  ) {
    if (json['type'] as int != RegExpDefinitionType.predefined.index) {
      return null;
    }
    final String? name = json['predefinedType'] as String?;
    if (name == null) {
      // Predefined extractors saved before presets were introduced used one
      // combined amount/currency pattern, which must remain intact for rules.
      return null;
    }
    return PredefinedRegExpDefinition.values.byName(name);
  }

  static NotificationExtractorInput _inputFromJson(
    Map<String, dynamic> json,
    PredefinedRegExpDefinition? predefinedType,
  ) {
    final String? value = json['input'] as String?;
    final NotificationExtractorInput persistedInput = value == null
        ? predefinedType?.input ?? NotificationExtractorInput.body
        : NotificationExtractorInput.values.byName(value);
    return _resolveInput(predefinedType, persistedInput);
  }

  static NotificationExtractorInput _resolveInput(
    PredefinedRegExpDefinition? predefinedType,
    NotificationExtractorInput requestedInput,
  ) => switch (predefinedType) {
    PredefinedRegExpDefinition.notificationTitle =>
      NotificationExtractorInput.title,
    PredefinedRegExpDefinition.notificationMessage =>
      NotificationExtractorInput.body,
    PredefinedRegExpDefinition.notificationDate =>
      NotificationExtractorInput.receivedAt,
    _ => requestedInput,
  };

  static String _newId() => newNotificationId();
}
