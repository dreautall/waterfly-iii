// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Swedish (`sv`).
class SSv extends S {
  SSv([String locale = 'sv']) : super(locale);

  @override
  String get accountRoleAssetCashWallet => 'Plånbok';

  @override
  String get accountRoleAssetCC => 'Kreditkort';

  @override
  String get accountRoleAssetDefault => 'Förvalt tillgångskonto';

  @override
  String get accountRoleAssetSavings => 'Sparkonto';

  @override
  String get accountRoleAssetShared => 'Delat tillgångskonto';

  @override
  String get accountsLabelAsset => 'Tillgångskonton';

  @override
  String get accountsLabelExpense => 'Kostnadskonton';

  @override
  String get accountsLabelLiabilities => 'Skulder';

  @override
  String get accountsLabelRevenue => 'Intäktskonton';

  @override
  String accountsLiabilitiesInterest(double interest, String period) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'weekly': 'vecka',
      'monthly': 'månad',
      'quarterly': 'kvartal',
      'halfyear': 'halvår',
      'yearly': 'år',
      'other': 'okänd',
    });
    return '$interest% ränta per $_temp0';
  }

  @override
  String billsAmountAndFrequency(
    String minValue,
    String maxvalue,
    String frequency,
    num skip,
  ) {
    String _temp0 = intl.Intl.selectLogic(frequency, {
      'weekly': 'veckovis',
      'monthly': 'månadsvis',
      'quarterly': 'kvartalsvis',
      'halfyear': 'halvårsvis',
      'yearly': 'årligen',
      'other': 'okänt',
    });
    String _temp1 = intl.Intl.pluralLogic(
      skip,
      locale: localeName,
      other: ', hoppar över $skip',
      zero: '',
    );
    return 'Räkningen matchar transaktioner mellan $minValue och $maxvalue. Upprepas $_temp0$_temp1.';
  }

  @override
  String get billsChangeLayoutTooltip => 'Ändra layout';

  @override
  String get billsChangeSortOrderTooltip => 'Ändra sorteringsordning';

  @override
  String get billsErrorLoading => 'Fel vid laddning av räkningar.';

  @override
  String billsExactAmountAndFrequency(
    String value,
    String frequency,
    num skip,
  ) {
    String _temp0 = intl.Intl.selectLogic(frequency, {
      'weekly': 'veckovis',
      'monthly': 'månadsvis',
      'quarterly': 'kvartalsvis',
      'halfyear': 'halvårsvis',
      'yearly': 'årligen',
      'other': 'okänt',
    });
    String _temp1 = intl.Intl.pluralLogic(
      skip,
      locale: localeName,
      other: ', hoppar över $skip',
      zero: '',
    );
    return 'Räkningen matchar transaktioner på $value. Upprepas $_temp0$_temp1.';
  }

  @override
  String billsExpectedOn(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Förväntad $dateString';
  }

  @override
  String billsFrequency(String frequency) {
    String _temp0 = intl.Intl.selectLogic(frequency, {
      'weekly': 'Veckovis',
      'monthly': 'Månadsvis',
      'quarterly': 'Kvartalsvis',
      'halfyear': 'Halvårsvis',
      'yearly': 'Årligen',
      'other': 'Okänt',
    });
    return '$_temp0';
  }

  @override
  String billsFrequencySkip(String frequency, num skip) {
    String _temp0 = intl.Intl.selectLogic(frequency, {
      'weekly': 'Veckovis',
      'monthly': 'Månadsvis',
      'quarterly': 'Kvartalsvis',
      'halfyear': 'Halvårsvis',
      'yearly': 'Årligen',
      'other': 'Okänt',
    });
    String _temp1 = intl.Intl.pluralLogic(
      skip,
      locale: localeName,
      other: ', hoppar över $skip',
      zero: '',
    );
    return '$_temp0$_temp1';
  }

  @override
  String get billsInactive => 'Inaktiv';

  @override
  String get billsIsActive => 'Räkningen aktiv';

  @override
  String get billsLayoutGroupSubtitle =>
      'Räkningar visas i sina tilldelade grupper.';

  @override
  String get billsLayoutGroupTitle => 'Grupp';

  @override
  String get billsLayoutListSubtitle =>
      'Räkningar visas i en lista sorterad efter vissa kriterier.';

  @override
  String get billsLayoutListTitle => 'Lista';

  @override
  String get billsListEmpty => 'Den här listan är för närvarande tom.';

  @override
  String get billsNextExpectedMatch => 'Nästa förväntade träff';

  @override
  String get billsNotActive => 'Räkningen är inaktiv';

  @override
  String get billsNotExpected => 'Ej förväntat denna period';

  @override
  String get billsNoTransactions => 'Inga transaktioner hittade.';

  @override
  String billsPaidOn(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Betald $dateString';
  }

  @override
  String get billsSortAlphabetical => 'Alfabetisk';

  @override
  String get billsSortByTimePeriod => 'Efter tidsperiod';

  @override
  String get billsSortFrequency => 'Frekvens';

  @override
  String get billsSortName => 'Namn';

  @override
  String get billsUngrouped => 'Ogrupperad';

  @override
  String get billsSettingsShowOnlyActive => 'Visa endast aktiva';

  @override
  String get billsSettingsShowOnlyActiveDesc =>
      'Visar endast aktiva prenumerationer.';

  @override
  String get billsSettingsShowOnlyExpected => 'Visa endast förväntade';

  @override
  String get billsSettingsShowOnlyExpectedDesc =>
      'Visar endast de prenumerationer som är förväntade (eller betalda) denna månad.';

  @override
  String get categoryDeleteConfirm =>
      'Är du säker på att du vill ta bort denna kategori? Transaktionerna kommer inte att tas bort, men kommer inte att ha en kategori längre.';

  @override
  String get categoryErrorLoading => 'Fel vid laddning av kategorier.';

  @override
  String get categoryFormLabelIncludeInSum => 'Inkludera i månadssumman';

  @override
  String get categoryFormLabelName => 'Kategorinamn';

  @override
  String get categoryMonthNext => 'Nästa Månad';

  @override
  String get categoryMonthPrev => 'Föregående månad';

  @override
  String get categorySumExcluded => 'exkluderad';

  @override
  String get categoryTitleAdd => 'Lägg till kategori';

  @override
  String get categoryTitleDelete => 'Ta bort kategori';

  @override
  String get categoryTitleEdit => 'Redigera kategori';

  @override
  String get catNone => '<ingen kategori>';

  @override
  String get catOther => 'Övrigt';

  @override
  String errorAPIInvalidResponse(String message) {
    return 'Ogiltigt svar från API: $message';
  }

  @override
  String get errorAPIUnavailable => 'API inte tillgängligt';

  @override
  String get errorFieldRequired => 'Detta fält är obligatoriskt.';

  @override
  String get errorInvalidURL => 'Ogiltig URL';

  @override
  String errorMinAPIVersion(String requiredVersion) {
    return 'Minsta Firefly API Version v$requiredVersion krävs. Vänligen uppdatera Firefly.';
  }

  @override
  String errorStatusCode(int code) {
    return 'Statuskod: $code';
  }

  @override
  String get errorUnknown => 'Okänt fel.';

  @override
  String get formButtonHelp => 'Hjälp';

  @override
  String get formButtonLogin => 'Logga in';

  @override
  String get formButtonLogout => 'Logga ut';

  @override
  String get formButtonRemove => 'Ta bort';

  @override
  String get formButtonResetLogin => 'Återställ inloggning';

  @override
  String get formButtonTransactionAdd => 'Lägg till transaktion';

  @override
  String get formButtonTryAgain => 'Försök igen';

  @override
  String get generalAccount => 'Konto';

  @override
  String get generalAssets => 'Tillgångar';

  @override
  String get generalBalance => 'Balans';

  @override
  String generalBalanceOn(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Saldo för $dateString';
  }

  @override
  String get generalBill => 'Räkning';

  @override
  String get generalBudget => 'Budget';

  @override
  String get generalCategory => 'Kategori';

  @override
  String get generalCurrency => 'Valuta';

  @override
  String get generalDateRangeCurrentMonth => 'Aktuell månad';

  @override
  String get generalDateRangeLast30Days => 'Senaste 30 dagarna';

  @override
  String get generalDateRangeCurrentYear => 'Aktuellt år';

  @override
  String get generalDateRangeLastYear => 'Förra året';

  @override
  String get generalDateRangeAll => 'Alla';

  @override
  String get generalDefault => 'förvald';

  @override
  String get generalDestinationAccount => 'Målkonto';

  @override
  String get generalDismiss => 'Stäng';

  @override
  String get generalEarned => 'Intjänat';

  @override
  String get generalError => 'Fel';

  @override
  String get generalExpenses => 'Utgifter';

  @override
  String get generalIncome => 'Inkomst';

  @override
  String get generalLeft => 'Left';

  @override
  String get generalLiabilities => 'Skulder';

  @override
  String get generalMultiple => 'multipla';

  @override
  String get generalNever => 'aldrig';

  @override
  String get generalReconcile => 'Avstämt';

  @override
  String get generalReset => 'Återställ';

  @override
  String get generalSourceAccount => 'Källkonto';

  @override
  String get generalSpent => 'Spenderat';

  @override
  String get generalSum => 'Summa';

  @override
  String get generalTarget => 'Mål';

  @override
  String get generalUnknown => 'Okänt';

  @override
  String get homeMainActionPrivacyMode =>
      'Show/Hide all amounts (Privacy Mode)';

  @override
  String homeMainBillsInterval(String period) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'weekly': 'veckovis',
      'monthly': 'månadsvis',
      'quarterly': 'kvartalsvis',
      'halfyear': 'årligen',
      'yearly': '',
      'other': 'okänd',
    });
    return ' ($_temp0)';
  }

  @override
  String get homeMainBillsTitle => 'Räkningar inför nästa vecka';

  @override
  String homeMainBudgetInterval(DateTime from, DateTime to, String period) {
    final intl.DateFormat fromDateFormat = intl.DateFormat.MMMd(localeName);
    final String fromString = fromDateFormat.format(from);
    final intl.DateFormat toDateFormat = intl.DateFormat.MMMd(localeName);
    final String toString = toDateFormat.format(to);

    return ' ($fromString till $toString, $period)';
  }

  @override
  String homeMainBudgetIntervalSingle(DateTime from, DateTime to) {
    final intl.DateFormat fromDateFormat = intl.DateFormat.MMMd(localeName);
    final String fromString = fromDateFormat.format(from);
    final intl.DateFormat toDateFormat = intl.DateFormat.MMMd(localeName);
    final String toString = toDateFormat.format(to);

    return ' ($fromString till $toString)';
  }

  @override
  String homeMainBudgetSum(String current, String status, String available) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'over': 'över',
      'other': 'kvar från',
    });
    return '$current $_temp0 $available';
  }

  @override
  String get homeMainBudgetTitle => 'Budgetar för den aktuella månaden';

  @override
  String get homeMainChartAccountsTitle => 'Kontosammanfattning';

  @override
  String get homeMainChartCategoriesTitle =>
      'Kategorisammanfattning för aktuell månad';

  @override
  String get homeMainChartDailyAvg => '7 dagars genomsnitt';

  @override
  String get homeMainChartDailyTitle => 'Daglig sammanfattning';

  @override
  String get homeMainChartNetEarningsTitle => 'Nettoinkomst';

  @override
  String get homeMainChartNetWorthTitle => 'Nettoförmögenhet';

  @override
  String get homeMainChartTagsTitle => 'Taggsammanfattning för aktuell månad';

  @override
  String get homePiggyAdjustDialogTitle => 'Spara/spendera pengar';

  @override
  String homePiggyDateStart(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Startdatum: $dateString';
  }

  @override
  String homePiggyDateTarget(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Måldatum: $dateString';
  }

  @override
  String get homeMainDialogSettingsTitle => 'Anpassa kontrollpanelen';

  @override
  String homePiggyLinked(String account) {
    return 'Länkad till $account';
  }

  @override
  String get homePiggyNoAccounts => 'Inga spargrisar har inrättats.';

  @override
  String get homePiggyNoAccountsSubtitle => 'Skapa några i webbgränssnittet!';

  @override
  String homePiggyRemaining(String amount) {
    return 'Kvar att spara: $amount';
  }

  @override
  String homePiggySaved(String amount) {
    return 'Sparat hittills: $amount';
  }

  @override
  String homePiggySavePerMonth(String amount) {
    return 'Save per month: $amount';
  }

  @override
  String get homePiggySavedMultiple => 'Hittills sparat:';

  @override
  String homePiggyTarget(String amount) {
    return 'Målbelopp: $amount';
  }

  @override
  String get homePiggyAccountStatus => 'Kontostatus';

  @override
  String get homePiggyAvailableAmounts => 'Tillgängliga belopp';

  @override
  String homePiggyAvailable(String amount) {
    return 'Tillgängligt: $amount';
  }

  @override
  String homePiggyInPiggyBanks(String amount) {
    return 'I spargrisar: $amount';
  }

  @override
  String homePiggyTotal(String amount) {
    return 'Total: $amount';
  }

  @override
  String get homeTabLabelBalance => 'Balansräkning';

  @override
  String get homeTabLabelMain => 'Start';

  @override
  String get homeTabLabelPiggybanks => 'Spargris';

  @override
  String get homeTabLabelTransactions => 'Transaktioner';

  @override
  String get homeTransactionsActionFilter => 'Filtrera listan';

  @override
  String get homeTransactionsDialogFilterAccountsAll => '<Alla konton>';

  @override
  String get homeTransactionsDialogFilterBillsAll => '<Alla räkningar>';

  @override
  String get homeTransactionsDialogFilterBillUnset => '<Utan räkning>';

  @override
  String get homeTransactionsDialogFilterBudgetsAll => '<All budgetar>';

  @override
  String get homeTransactionsDialogFilterBudgetUnset => '<Utan budget>';

  @override
  String get homeTransactionsDialogFilterCategoriesAll => '<All kategorier>';

  @override
  String get homeTransactionsDialogFilterCategoryUnset => '<Utan kategori>';

  @override
  String get homeTransactionsDialogFilterCurrenciesAll => '<Alla valutor>';

  @override
  String get homeTransactionsDialogFilterDateRange => 'Datumintervall';

  @override
  String get homeTransactionsDialogFilterFutureTransactions =>
      'Visa framtida transaktioner';

  @override
  String get homeTransactionsDialogFilterSearch => 'Sökord';

  @override
  String get homeTransactionsDialogFilterTitle => 'Välj filter';

  @override
  String get homeTransactionsEmpty => 'Inga transaktioner hittade.';

  @override
  String homeTransactionsMultipleCategories(int num) {
    return '$num kategorier';
  }

  @override
  String get homeTransactionsSettingsShowTags =>
      'Visa taggar i transaktionslista';

  @override
  String get liabilityDirectionCredit => 'Jag är skyldig denna skuld';

  @override
  String get liabilityDirectionDebit => 'Jag har denna skuld';

  @override
  String get liabilityTypeDebt => 'Skuld';

  @override
  String get liabilityTypeLoan => 'Lån';

  @override
  String get liabilityTypeMortgage => 'Bolån';

  @override
  String get loginAbout =>
      'För att använda Waterfly III på ett produktivt sätt behöver du din egen server med en Firefly III instans eller Firefly III-tillägget för Home Assistant.\n\nAnge hela URL: en samt en personlig åtkomst-token (inställningar -> Profil -> OAuth -> Personlig åtkomst-token) nedan.';

  @override
  String get loginFormButtonHideHeaders => 'Dölj rubriker';

  @override
  String get loginFormButtonShowHeaders => 'Anpassade rubriker';

  @override
  String get loginFormLabelAPIKey => 'Giltig API-nyckel';

  @override
  String get loginFormLabelHeaders => 'Anpassade rubriker (valfritt)';

  @override
  String get loginFormLabelHeadersHelp =>
      'En per rad, format: Rubriknamn: värde';

  @override
  String get loginFormLabelHost => 'Värd URL';

  @override
  String get loginWelcome => 'Välkommen till Waterfly III';

  @override
  String get logoutConfirmation => 'Är du säker på att du vill logga ut?';

  @override
  String get navigationAccounts => 'Konton';

  @override
  String get navigationBills => 'Räkningar';

  @override
  String get navigationCategories => 'Kategorier';

  @override
  String get navigationMain => 'Kontrollpanel';

  @override
  String get generalSettings => 'Inställningar';

  @override
  String get no => 'Nej';

  @override
  String numPercent(double num) {
    final intl.NumberFormat numNumberFormat =
        intl.NumberFormat.decimalPercentPattern(
          locale: localeName,
          decimalDigits: 0,
        );
    final String numString = numNumberFormat.format(num);

    return '$numString';
  }

  @override
  String numPercentOf(double perc, String of) {
    final intl.NumberFormat percNumberFormat =
        intl.NumberFormat.decimalPercentPattern(
          locale: localeName,
          decimalDigits: 0,
        );
    final String percString = percNumberFormat.format(perc);

    return '$percString av $of';
  }

  @override
  String get settingsDialogDebugInfo =>
      'Du kan aktivera och skicka felsökningsloggar här. Dessa har en dålig inverkan på prestandan, så var snäll och aktivera dem inte om du inte rekommenderas att göra det. Inaktivering av loggning kommer att ta bort den lagrade loggen.';

  @override
  String get settingsDialogDebugMailCreate => 'Skapa e-post';

  @override
  String get settingsDialogDebugMailDisclaimer =>
      'VARNING: Ett e-postutkast öppnas med loggfilen bifogad (i textformat). Loggarna kan innehålla känslig information, såsom värdnamnet för din Firefly instans (även om jag försöker undvika loggning av några hemligheter, såsom api nyckel). Läs igenom loggen noga och censurera all information som du inte vill dela och/eller inte är relevant för det problem du vill rapportera.\n\nSkicka inte in loggar utan föregående överenskommelse via mail/GitHub. Jag kommer att ta bort alla loggar som skickas utan kontext av sekretessskäl. Ladda aldrig upp loggen ocensurerad till GitHub eller någon annanstans.';

  @override
  String get settingsDialogDebugSendButton => 'Skicka loggar via e-post';

  @override
  String get settingsDialogDebugTitle => 'Felsökningsloggar';

  @override
  String get settingsDialogLanguageTitle => 'Välj språk';

  @override
  String get settingsDialogThemeTitle => 'Välj tema';

  @override
  String get settingsFAQ => 'Vanliga frågor';

  @override
  String get settingsFAQHelp =>
      'Öppnas i webbläsaren. Endast tillgänglig på engelska.';

  @override
  String get settingsLanguage => 'Språk';

  @override
  String get settingsLockscreen => 'Låsskärm';

  @override
  String get settingsLockscreenHelp => 'Require authentication on app startup';

  @override
  String get settingsLockscreenInitial =>
      'Vänligen autentisera för att aktivera låsskärmen.';

  @override
  String get settingsNLAppAccount => 'Förvalt konto';

  @override
  String get settingsNLAppAccountDynamic => '<Dynamiskt>';

  @override
  String get settingsNLAppAdd => 'Lägg till app';

  @override
  String get settingsNLAppAddHelp =>
      'Klicka för att lägga till en app att lyssna efter. Endast kvalificerade appar visas i listan.';

  @override
  String get settingsNLAppAddInfo =>
      'Gör några transaktioner där du får telefonaviseringar för att lägga till appar i den här listan. Om appen fortfarande inte dyker upp, vänligen rapportera det till app@vogt.pw.';

  @override
  String get settingsNLAutoAdd => 'Skapa transaktion utan interaktion';

  @override
  String get settingsNLDescription =>
      'Den här tjänsten låter dig hämta transaktionsdetaljer från inkommande pushnotifikationer. Du kan även välja ett förvalt konto som transaktionen ska göras på - om inget värde ges försöker den extrahera kontot från notifikationen.';

  @override
  String get settingsNLEmptyNote => 'Håll anteckningsfältet tomt';

  @override
  String get settingsNLHistory => 'Aviseringshistorik';

  @override
  String get settingsNLHistoryEmpty => 'Inga aviseringar har registrerats än.';

  @override
  String settingsNLHistoryLongDescription(int notificationHistorySize) {
    String _temp0 = intl.Intl.pluralLogic(
      notificationHistorySize,
      locale: localeName,
      other:
          'Detta är historiken för de senaste $notificationHistorySize aviseringarna som tagits emot av appen. Dessutom kan du skapa transaktioner från (giltiga) aviseringar eller se anledningen till varför en avisering inte kunde bearbetas.',
      one:
          'Detta är historiken för den senaste av Aviseringen som tagits emot av appen. Dessutom kan du skapa transaktioner från (giltiga) aviseringar eller se anledningen till varför en avisering inte kunde bearbetas.',
    );
    return '$_temp0';
  }

  @override
  String settingsNLHistoryRejectedReason(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'noMoney': 'Inget monetärt värde hittades',
      'noCurrency': 'Ingen valuta hittades',
      'appNotUsed': 'Appen är inte aktiverad för avlyssning',
      'other': 'Okänd anledning',
    });
    return 'Avisering hoppades över: $_temp0.';
  }

  @override
  String get settingsNLHistoryShortDescription => 'Lista tidigare aviseringar';

  @override
  String get settingsNLPermissionGrant => 'Tryck för att bevilja tillstånd.';

  @override
  String get settingsNLPermissionNotGranted => 'Behörighet inte beviljad.';

  @override
  String get settingsNLPermissionRemove => 'Ta bort behörigheten?';

  @override
  String get settingsNLPermissionRemoveHelp =>
      'För att avaktivera den här tjänsten, tryck på appen och ta bort behörigheterna på den nästa skärmen.';

  @override
  String get settingsNLPrefillTXTitle =>
      'Fyll i transaktionstiteln med nofikationstiteln i förväg';

  @override
  String get settingsNLRegularExpression => 'Reguljärt uttryck (valfritt)';

  @override
  String get settingsNLRegularExpressionInvalid => 'Ogiltigt reguljärt uttryck';

  @override
  String get settingsNLServiceChecking => 'Kontrollerar status…';

  @override
  String settingsNLServiceCheckingError(String error) {
    return 'Fel vid kontroll av status: $error';
  }

  @override
  String get settingsNLServiceRunning => 'Tjänsten körs.';

  @override
  String get settingsNLServiceStatus => 'Tjänstestatus';

  @override
  String get settingsNLServiceStopped => 'Tjänsten är stoppad.';

  @override
  String get settingsNotificationListener => 'Notifikationslyssningstjänst';

  @override
  String get settingsServerConnection => 'Serveranslutning';

  @override
  String get settingsServerConnectionUpdated =>
      'Anslutningsinställningar uppdaterade.';

  @override
  String get settingsTag => 'Tag Transactions';

  @override
  String get settingsTagAllHelp =>
      'Automatically add a tag for all new transactions.';

  @override
  String settingsTagList(int count, String tags) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'tags: $tags',
      one: 'tag: $tags',
    );
    return 'Selected $_temp0';
  }

  @override
  String get settingsTagNLHelp =>
      'Automatically add a tag for transactions created from the listener.';

  @override
  String get settingsTheme => 'Apptema';

  @override
  String get settingsThemeDynamicColors => 'Dynamiska färger';

  @override
  String settingsThemeValue(String theme) {
    String _temp0 = intl.Intl.selectLogic(theme, {
      'dark': 'Mörkt läge',
      'light': 'Ljust läge',
      'other': 'Systemstandard',
    });
    return '$_temp0';
  }

  @override
  String get settingsUseServerTimezone => 'Använd serverns tidszon';

  @override
  String get settingsUseServerTimezoneHelp =>
      'Visa alla tider i serverns tidszon. Detta härmar beteendet hos webbgränssnittet.';

  @override
  String get settingsAccountsShowOnlyActive => 'Show only active accounts';

  @override
  String get settingsAccountsShowOnlyActiveHelp =>
      'Hide inactive accounts in the accounts list.';

  @override
  String get settingsVersion => 'Appversion';

  @override
  String get settingsVersionChecking => 'kontrollerar…';

  @override
  String get tagNone => '<no tag>';

  @override
  String get transactionAttachments => 'Bilagor';

  @override
  String get transactionDeleteConfirm =>
      'Är du säker att du vill radera denna transaktion?';

  @override
  String get transactionDialogAttachmentsDelete => 'Ta bort bifogad fil';

  @override
  String get transactionDialogAttachmentsDeleteConfirm =>
      'Är du säker på att du vill radera bilagan?';

  @override
  String get transactionDialogAttachmentsErrorDownload =>
      'Kunde inte ladda ner filen.';

  @override
  String transactionDialogAttachmentsErrorOpen(String error) {
    return 'Kunde inte öppna filen: $error';
  }

  @override
  String transactionDialogAttachmentsErrorUpload(String error) {
    return 'Kunde inte ladda upp filen: $error';
  }

  @override
  String get transactionDialogAttachmentsTitle => 'Bilagor';

  @override
  String get transactionDialogBillNoBill => 'Ingen faktura';

  @override
  String get transactionDialogBillTitle => 'Länk till faktura';

  @override
  String get transactionDialogCurrencyTitle => 'Välj valuta';

  @override
  String get transactionDialogPiggyNoPiggy => 'Ingen spargris';

  @override
  String get transactionDialogPiggyTitle => 'Koppla till spargris';

  @override
  String get transactionDialogTagsAdd => 'Lägg till Tagg';

  @override
  String get transactionDialogTagsHint => 'Sök/Lägg till tagg';

  @override
  String get transactionDialogTagsTitle => 'Välj taggar';

  @override
  String get transactionDuplicate => 'Dubblett';

  @override
  String get transactionErrorInvalidAccount => 'Ogiltigt konto';

  @override
  String get transactionErrorInvalidBudget => 'Ogiltig budget';

  @override
  String get transactionErrorNoAccounts => 'Fyll i kontona först.';

  @override
  String get transactionErrorNoAssetAccount =>
      'Vänligen välj ett tillgångskonto.';

  @override
  String get transactionErrorTitle => 'Vänligen ange en titel.';

  @override
  String get transactionFormLabelAccountDestination => 'Till konto';

  @override
  String get transactionFormLabelAccountForeign => 'Mottagarkonto';

  @override
  String get transactionFormLabelAccountOwn => 'Källkonto';

  @override
  String get transactionFormLabelAccountSource => 'Källkonto';

  @override
  String get transactionFormLabelNotes => 'Anteckningar';

  @override
  String get transactionFormLabelTags => 'Taggar';

  @override
  String get transactionFormLabelTitle => 'Transaktionstitel';

  @override
  String get transactionSplitAdd => 'Lägg till delad transaktion';

  @override
  String get transactionSplitChangeCurrency => 'Ändra delad valuta';

  @override
  String get transactionSplitChangeDestinationAccount =>
      'Ändra mottagarkonto för delad transaktion';

  @override
  String get transactionSplitChangeSourceAccount =>
      'Ändra avsändarkonto för delad transaktion';

  @override
  String get transactionSplitChangeTarget => 'Ändra delat målkonto';

  @override
  String get transactionSplitDelete => 'Ta bort delning';

  @override
  String get transactionTitleAdd => 'Lägg till transaktion';

  @override
  String get transactionTitleDelete => 'Ta bort transaktion';

  @override
  String get transactionTitleEdit => 'Ändra transaktion';

  @override
  String get transactionTypeDeposit => 'Insättning';

  @override
  String get transactionTypeTransfer => 'Överföring';

  @override
  String get transactionTypeWithdrawal => 'Uttag';
}
