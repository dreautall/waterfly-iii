// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Persian (`fa`).
class SFa extends S {
  SFa([String locale = 'fa']) : super(locale);

  @override
  String get notificationsCurrenciesTitle => 'Recognized currencies';

  @override
  String get notificationsCurrenciesExtractorDescription =>
      'This preset uses the saved Recognized currencies list. Editing its regular expression switches to a custom pattern that does not use that list.';

  @override
  String notificationsCurrenciesPossibleUnrecognized(String markers) {
    return 'Possible unrecognized currency: $markers. No recognized currency matched the number beside it. Check the codes and symbols enabled in Firefly III, then refresh Recognized currencies in notification settings.';
  }

  @override
  String get notificationsCurrenciesSection => 'Currency recognition';

  @override
  String get notificationsCurrenciesDescription =>
      'These codes and symbols help find amounts in notifications. They come from your connected Firefly III server.';

  @override
  String get notificationsCurrenciesSource => 'Synced from Firefly III';

  @override
  String get notificationsCurrenciesNeverSynced => 'No saved currency list yet';

  @override
  String notificationsCurrenciesUpdated(String date) {
    return 'Last updated $date';
  }

  @override
  String get notificationsCurrenciesRefresh => 'Refresh from Firefly';

  @override
  String get notificationsCurrenciesRefreshPolicy =>
      'Refreshes automatically when you open this page if the list is over 24 hours old. A saved copy is used offline. If no saved list is available, notification processing tries to fetch it automatically.';

  @override
  String get notificationsCurrenciesLoadFailure =>
      'Could not load currencies from Firefly III. Check your connection and try refreshing again.';

  @override
  String get notificationsCurrenciesRefreshFailure =>
      'Could not refresh currencies. The last saved list is still in use.';

  @override
  String get notificationsCurrenciesUnavailable =>
      'No enabled currencies are available for notification recognition. Open Recognized currencies in notification settings and refresh after enabling currencies in Firefly III.';

  @override
  String get notificationsCurrenciesEnabled => 'Currencies';

  @override
  String get notificationsCurrenciesColumns =>
      'Currency code on the left, configured symbol on the right.';

  @override
  String get notificationsCurrenciesDisabled => 'Disabled currencies';

  @override
  String get notificationsCurrenciesDisabledDescription =>
      'Shown for reference only. These currencies are not used to recognize notification amounts.';

  @override
  String get notificationsCurrenciesSharedSymbol => 'Shared symbol';

  @override
  String get notificationsCurrenciesSharedExplanation =>
      'Shared symbols do not uniquely identify a currency. Use a currency code or a fixed currency in your rule.';

  @override
  String get notificationsCurrenciesManageTitle =>
      'Something missing or incorrect?';

  @override
  String get notificationsCurrenciesManageDescription =>
      'Edit or enable the currency in Firefly III, then refresh this list. Currencies cannot be edited here.';

  @override
  String get notificationsCurrenciesNoSymbol => 'No symbol';

  @override
  String notificationsCurrenciesSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count currencies',
      one: '1 currency',
      zero: 'No currencies',
    );
    return '$_temp0';
  }

  @override
  String get notificationStorageTitle => 'Notifications';

  @override
  String get notificationStorageUnavailable => 'Notification setup unavailable';

  @override
  String get notificationStorageDescription =>
      'Waterfly cannot read its local notification database. Notification processing is paused.';

  @override
  String get notificationStorageAccessEnabled =>
      'Notification access is enabled';

  @override
  String get notificationStorageAccessDisabled =>
      'Notification access is not enabled';

  @override
  String get notificationStorageProcessorReady =>
      'Background processor is responding';

  @override
  String get notificationStorageProcessorUnverified =>
      'Background processor readiness is not confirmed';

  @override
  String get notificationStoragePaused => 'Processing is paused';

  @override
  String get notificationStorageOptions =>
      'Retry first. If the problem persists, restore an exported configuration or start with an empty notification setup.';

  @override
  String get notificationStorageRetry => 'Retry';

  @override
  String get notificationStorageRestore => 'Restore configuration';

  @override
  String get notificationStorageFresh => 'Start fresh';

  @override
  String get notificationStorageUnaffected =>
      'Your Firefly III transactions and login are unaffected.';

  @override
  String get notificationStorageDetails => 'Technical details';

  @override
  String notificationStorageDiagnostic(String code) {
    return 'The notification database could not be opened.\nError: $code';
  }

  @override
  String get notificationStorageConfirm =>
      'Replace the local notification setup? Existing definitions, history and alerts will no longer be shown. The old database will be retained on this device. Your login and Firefly III transactions are unaffected. Restored definitions will ask you to confirm each transaction; automatic creation is disabled.';

  @override
  String get notificationStorageRestoreFailed =>
      'The configuration could not be restored. Choose a valid Waterfly notification backup and try again. Your original database is retained on this device.';

  @override
  String get accountRoleAssetCashWallet => 'کیف پول نقد\n';

  @override
  String get accountRoleAssetCC => 'کارت اعتباری';

  @override
  String get accountRoleAssetDefault => 'حساب دارایی پیش فرض\n';

  @override
  String get accountRoleAssetSavings => 'حساب پس انداز';

  @override
  String get accountRoleAssetShared => 'حساب دارایی مشترک\n';

  @override
  String get accountsLabelAsset => 'حساب های دارایی';

  @override
  String get accountsLabelExpense => 'حساب‌های هزینه';

  @override
  String get accountsLabelLiabilities => 'بدهی ها';

  @override
  String get accountsLabelRevenue => 'حساب‌های درآمد';

  @override
  String accountsLiabilitiesInterest(double interest, String period) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'weekly': 'هفته',
      'monthly': 'ماه',
      'quarterly': 'سه‌ماهه',
      'halfyear': 'نیم‌ساله',
      'yearly': 'سال',
      'other': 'نامشخص',
    });
    return '$interest% سود به ازای هر $_temp0';
  }

  @override
  String billsAmountAndFrequency(
    String minValue,
    String maxvalue,
    String frequency,
    num skip,
  ) {
    String _temp0 = intl.Intl.selectLogic(frequency, {
      'weekly': 'هفتگی',
      'monthly': 'ماهیانه',
      'quarterly': 'سه‌ماهه',
      'halfyear': 'نیم‌ساله',
      'yearly': 'سالیانه',
      'other': 'نامشخص',
    });
    String _temp1 = intl.Intl.pluralLogic(
      skip,
      locale: localeName,
      other: '، از $skip گذر می‌کند',
      zero: '',
    );
    return 'قبض مطابق با تراکنش‌ها بین $minValue و $maxvalue است. تکرارها $_temp0$_temp1.';
  }

  @override
  String get billsChangeLayoutTooltip => 'تغییر چیدمان';

  @override
  String get billsChangeSortOrderTooltip => 'تغییر ترتیب مرتب‌سازی\n';

  @override
  String get billsErrorLoading => 'خطا در بارگیری صورتحساب.\n';

  @override
  String billsExactAmountAndFrequency(
    String value,
    String frequency,
    num skip,
  ) {
    String _temp0 = intl.Intl.selectLogic(frequency, {
      'weekly': 'هفتگی',
      'monthly': 'ماهیانه',
      'quarterly': 'سه‌ماهه',
      'halfyear': 'نیم‌ساله',
      'yearly': 'سالیانه',
      'other': 'نامشخص',
    });
    String _temp1 = intl.Intl.pluralLogic(
      skip,
      locale: localeName,
      other: '، از $skip گذر می‌کند',
      zero: '',
    );
    return 'قبض با تراکنش‌های مبلغ $value مطابقت دارد. تکرارها $_temp0$_temp1.';
  }

  @override
  String billsExpectedOn(DateTime date) {
    return 'تاریخ مورد انتظار: :date\n\n\n\n\n\n';
  }

  @override
  String billsFrequency(String frequency) {
    String _temp0 = intl.Intl.selectLogic(frequency, {
      'weekly': 'هفتگی',
      'monthly': 'ماهیانه',
      'quarterly': 'سه‌ماهه',
      'halfyear': 'نیم‌ساله',
      'yearly': 'سالیانه',
      'other': 'نامشخص',
    });
    return '$_temp0';
  }

  @override
  String billsFrequencySkip(String frequency, num skip) {
    String _temp0 = intl.Intl.selectLogic(frequency, {
      'weekly': 'هفتگی',
      'monthly': 'ماهیانه',
      'quarterly': 'سه‌ماهه',
      'halfyear': 'نیم‌ساله',
      'yearly': 'سالیانه',
      'other': 'نامشخص',
    });
    String _temp1 = intl.Intl.pluralLogic(
      skip,
      locale: localeName,
      other: '، از $skip گذر می‌کند',
      zero: '',
    );
    return '$_temp0$_temp1';
  }

  @override
  String get billsInactive => 'غیر فعال';

  @override
  String get billsIsActive => 'قبض فعال است\n\n\n\n\n\n';

  @override
  String get billsLayoutGroupSubtitle =>
      'صورت‌حساب‌ها در گروه‌های اختصاص داده شده نمایش داده می‌شوند.\n';

  @override
  String get billsLayoutGroupTitle => 'گروه';

  @override
  String get billsLayoutListSubtitle =>
      'صورت‌حساب‌ها در فهرستی که بر اساس معیارهای خاصی مرتب شده‌اند نمایش داده می‌شوند.\n';

  @override
  String get billsLayoutListTitle => 'لیست';

  @override
  String get billsListEmpty => 'لیست در حال حاضر خالی است.\n';

  @override
  String get billsNextExpectedMatch => 'مسابقه بعدی مورد انتظار\n';

  @override
  String get billsNotActive => 'قبض غیرفعال است\n\n\n\n\n\n';

  @override
  String get billsNotExpected => 'این دوره انتظار نمی رود\n';

  @override
  String get billsNoTransactions => 'هیچ تراکنشی یافت نشد';

  @override
  String billsPaidOn(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'پرداخت شده $dateString\n';
  }

  @override
  String get billsSortAlphabetical => 'الفبایی';

  @override
  String get billsSortByTimePeriod => 'بر اساس دوره زمانی\n';

  @override
  String get billsSortFrequency => 'فرکانس';

  @override
  String get billsSortName => 'نام';

  @override
  String get billsUngrouped => 'گروه‌بندی نشده';

  @override
  String get billsSettingsShowOnlyActive => 'فقط فعال‌ها را نمایش بده';

  @override
  String get billsSettingsShowOnlyActiveDesc =>
      'فقط اشتراک‌های فعال را نمایش می‌دهد.';

  @override
  String get billsSettingsShowOnlyExpected => 'فقط مورد انتظارها را نمایش بده';

  @override
  String get billsSettingsShowOnlyExpectedDesc =>
      'فقط آن اشتراک‌هایی را نمایش می‌دهد که در این ماه مورد انتظار (یا پرداخت شده) هستند.';

  @override
  String get categoryDeleteConfirm =>
      'آیا مطمئن هستید که می‌خواهید این دسته را حذف کنید؟ تراکنش ها حذف نمی شوند، اما دیگر دسته بندی نخواهند داشت.\n';

  @override
  String get categoryErrorLoading => 'خطا در بارگیری دسته‌ها.\n';

  @override
  String get categoryFormLabelIncludeInSum => 'در جمع ماهیانه لحاظ شود\n';

  @override
  String get categoryFormLabelName => 'نام دسته';

  @override
  String get categoryMonthNext => 'ماه آینده';

  @override
  String get categoryMonthPrev => 'ماه قبل';

  @override
  String get categorySumExcluded => 'مستثتی شده';

  @override
  String get categoryTitleAdd => 'افزودن دسته';

  @override
  String get categoryTitleDelete => 'حذف دسته';

  @override
  String get categoryTitleEdit => 'ویرایش دسته‌ بندی';

  @override
  String get catNone => '<no category>';

  @override
  String get catOther => 'دیگر';

  @override
  String errorAPIInvalidResponse(String message) {
    return 'پاسخ نامعتبر از API: $message\n';
  }

  @override
  String get errorAPIUnavailable => 'API در دسترس نیست\n';

  @override
  String get errorFieldRequired => 'این فیلد الزامی است.\n';

  @override
  String get errorInvalidURL => 'آدرس نامعتبر';

  @override
  String errorMinAPIVersion(String requiredVersion) {
    return 'حداقل نسخه Firefly API v$requiredVersion مورد نیاز است. لطفا ارتقا دهید.\n';
  }

  @override
  String errorStatusCode(int code) {
    return 'کد وضعیت: $code\n';
  }

  @override
  String get errorUnknown => 'خطای ناشناخته.\n';

  @override
  String get formButtonHelp => 'راهنما';

  @override
  String get formButtonLogin => 'ورود';

  @override
  String get formButtonLogout => 'خروج از سیستم';

  @override
  String get formButtonRemove => 'پاک کردن';

  @override
  String get formButtonResetLogin => 'بازنشانی ورود به سیستم\n';

  @override
  String get formButtonTransactionAdd => 'افزودن تراکنش';

  @override
  String get formButtonTryAgain => 'دوباره سعی کنید';

  @override
  String get generalAccount => 'حساب';

  @override
  String get generalAssets => 'دارایی ها';

  @override
  String get generalBalance => 'مانده حساب';

  @override
  String generalBalanceOn(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'موجودی در تاریخ $dateString';
  }

  @override
  String get generalBill => 'صورت حساب';

  @override
  String get generalBudget => 'بودجه';

  @override
  String get generalCategory => 'دسته‌بندی';

  @override
  String get generalCurrency => 'واحدپول';

  @override
  String get generalDateRangeCurrentMonth => 'ماه جاری';

  @override
  String get generalDateRangeLast30Days => '۳۰ روز گذشته';

  @override
  String get generalDateRangeCurrentYear => 'سال جاری';

  @override
  String get generalDateRangeLastYear => 'سال گذشته';

  @override
  String get generalDateRangeAll => 'همه';

  @override
  String get generalDefault => 'پیش فرض';

  @override
  String get generalDestinationAccount => 'حساب مقصد';

  @override
  String get generalDismiss => 'نادیده گرفتن';

  @override
  String get generalEarned => 'به دست آورده';

  @override
  String get generalError => 'خطا';

  @override
  String get generalExpenses => 'هزینه ها';

  @override
  String get generalIncome => 'درآمد';

  @override
  String get generalLeft => 'Left';

  @override
  String get generalLiabilities => 'بدهی ها';

  @override
  String get generalMultiple => 'چندتایی';

  @override
  String get generalNever => 'هرگز';

  @override
  String get generalReconcile => 'مغایرت گیری شده';

  @override
  String get generalReset => 'تنظیم مجدد';

  @override
  String get generalSourceAccount => 'حساب مبدأ';

  @override
  String get generalSpent => 'خرج شده';

  @override
  String get generalSum => 'مجموع';

  @override
  String get generalTarget => 'هدف';

  @override
  String get generalUnknown => 'ناشناخته';

  @override
  String get homeMainActionPrivacyMode =>
      'Show/Hide all amounts (Privacy Mode)';

  @override
  String homeMainBillsInterval(String period) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'weekly': 'هفتگی',
      'monthly': 'ماهیانه',
      'quarterly': 'سه‌ماهه',
      'halfyear': 'نیم‌ساله',
      'yearly': 'سالیانه',
      'other': 'نامشخص',
    });
    return '($_temp0)';
  }

  @override
  String get homeMainBillsTitle => 'صورت حساب های هفته آینده\n';

  @override
  String homeMainBudgetInterval(DateTime from, DateTime to, String period) {
    final intl.DateFormat fromDateFormat = intl.DateFormat.MMMd(localeName);
    final String fromString = fromDateFormat.format(from);
    final intl.DateFormat toDateFormat = intl.DateFormat.MMMd(localeName);
    final String toString = toDateFormat.format(to);

    return '($fromString تا $toString، $period)';
  }

  @override
  String homeMainBudgetIntervalSingle(DateTime from, DateTime to) {
    final intl.DateFormat fromDateFormat = intl.DateFormat.MMMd(localeName);
    final String fromString = fromDateFormat.format(from);
    final intl.DateFormat toDateFormat = intl.DateFormat.MMMd(localeName);
    final String toString = toDateFormat.format(to);

    return '($fromString تا $toString)';
  }

  @override
  String homeMainBudgetSum(String current, String status, String available) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'over': 'از',
      'other': 'باقیمانده از',
    });
    return '$current $_temp0 $available';
  }

  @override
  String get homeMainBudgetTitle => 'بودجه ماه جاری';

  @override
  String get homeMainChartAccountsTitle => 'خلاصه حساب\n';

  @override
  String get homeMainChartCategoriesTitle => 'خلاصه دسته برای ماه جاری\n';

  @override
  String get homeMainChartDailyAvg => 'میانگین 7 روز\n';

  @override
  String get homeMainChartDailyTitle => 'خلاصه روزانه';

  @override
  String get homeMainChartNetEarningsTitle => 'دریافتی خالص';

  @override
  String get homeMainChartNetWorthTitle => 'ارزش خالص\n';

  @override
  String get homeMainChartTagsTitle => 'خلاصه برچسب‌ها برای ماه جاری';

  @override
  String get homePiggyAdjustDialogTitle => 'پس انداز/خرج پول\n';

  @override
  String homePiggyDateStart(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'تاریخ شروع: $dateString\n';
  }

  @override
  String homePiggyDateTarget(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'تاریخ هدف: $dateString\n';
  }

  @override
  String get homeMainDialogSettingsTitle => 'سفارشی‌سازی داشبورد';

  @override
  String homePiggyLinked(String account) {
    return 'لینک به $account\n';
  }

  @override
  String get homePiggyNoAccounts => 'هیچ پس‌اندازی تنظیم نشده است.\n\n';

  @override
  String get homePiggyNoAccountsSubtitle => 'مقداری در رابط وب ایجاد کنید!\n';

  @override
  String homePiggyRemaining(String amount) {
    return 'باقی مانده برای ذخیره: $amount\n';
  }

  @override
  String homePiggySaved(String amount) {
    return 'ذخیره شده تا کنون: $amount\n';
  }

  @override
  String homePiggySavePerMonth(String amount) {
    return 'Save per month: $amount';
  }

  @override
  String get homePiggySavedMultiple => 'تاکنون ذخیره شده:';

  @override
  String homePiggyTarget(String amount) {
    return 'مقدار هدف: $amount\n';
  }

  @override
  String get homePiggyAccountStatus => 'وضعیت حساب';

  @override
  String get homePiggyAvailableAmounts => 'مبالغ موجود';

  @override
  String homePiggyAvailable(String amount) {
    return 'موجود: $amount';
  }

  @override
  String homePiggyInPiggyBanks(String amount) {
    return 'در قلک‌ها: $amount';
  }

  @override
  String homePiggyTotal(String amount) {
    return 'Total: $amount';
  }

  @override
  String get homeTabLabelBalance => 'ترازنامه';

  @override
  String get homeTabLabelMain => 'اصلی';

  @override
  String get homeTabLabelPiggybanks => 'صندوق پس‌انداز\n\n\n\n\n\n';

  @override
  String get homeTabLabelTransactions => 'تراکنش‌ها';

  @override
  String get homeTransactionsActionFilter => 'لیست فیلتر';

  @override
  String get homeTransactionsDialogFilterAccountsAll => '<همه حساب‌ها>';

  @override
  String get homeTransactionsDialogFilterBillsAll => '<همه قبوض>';

  @override
  String get homeTransactionsDialogFilterBillUnset =>
      '<بدون تنظیم صورت حساب>\n';

  @override
  String get homeTransactionsDialogFilterBudgetsAll => '<همه بودجه‌ها>\n';

  @override
  String get homeTransactionsDialogFilterBudgetUnset => '<بدون تنظیم بودجه>\n';

  @override
  String get homeTransactionsDialogFilterCategoriesAll => '<همه دسته‌ها>\n';

  @override
  String get homeTransactionsDialogFilterCategoryUnset => '<بدون دسته بندی>\n';

  @override
  String get homeTransactionsDialogFilterCurrenciesAll => '<همه ارزها>\n';

  @override
  String get homeTransactionsDialogFilterDateRange => 'بازه زمانی';

  @override
  String get homeTransactionsDialogFilterFutureTransactions =>
      'نمایش معاملات آتی\n';

  @override
  String get homeTransactionsDialogFilterSearch => 'عبارت جستجو';

  @override
  String get homeTransactionsDialogFilterTitle => 'فیلترها را انتخاب کنید';

  @override
  String get homeTransactionsEmpty => 'هیچ تراکنشی یافت نشد';

  @override
  String homeTransactionsMultipleCategories(int num) {
    return '$num دسته\n';
  }

  @override
  String get homeTransactionsSettingsShowTags =>
      'نمایش برچسب‌ها در لیست تراکنش‌ها';

  @override
  String get liabilityDirectionCredit => 'این بدهی متعلق به من است';

  @override
  String get liabilityDirectionDebit => 'این بدهی را بدهکارم\n';

  @override
  String get liabilityTypeDebt => 'بدهی';

  @override
  String get liabilityTypeLoan => 'وام';

  @override
  String get liabilityTypeMortgage => 'رهن';

  @override
  String get loginAbout =>
      'برای استفاده مؤثر از Waterfly III به سرور خود با نمونه Firefly III یا افزونه Firefly III برای Home Assistant نیاز دارید.\n\nلطفاً URL کامل و همچنین یک نشانه دسترسی شخصی (تنظیمات -> نمایه -> OAuth -> رمز دسترسی شخصی) را در زیر وارد کنید.\n';

  @override
  String get loginFormButtonHideHeaders => 'مخفی‌سازی سرآیندها';

  @override
  String get loginFormButtonShowHeaders => 'سرآیندهای سفارشی';

  @override
  String get loginFormLabelAPIKey => 'کلید API معتبر\n';

  @override
  String get loginFormLabelHeaders => 'سرآیندهای سفارشی (اختیاری)';

  @override
  String get loginFormLabelHeadersHelp =>
      'هر مورد در یک خط، قالب: HeaderName: value';

  @override
  String get loginFormLabelHost => 'URL میزبان\n';

  @override
  String get loginWelcome => 'به Waterfly III خوش آمدید\n';

  @override
  String get logoutConfirmation => 'آیا برای خارج شدن مطمئن هستید؟\n';

  @override
  String get navigationAccounts => 'حساب‌ها';

  @override
  String get navigationBills => 'صورت حساب';

  @override
  String get navigationCategories => 'دسته\n';

  @override
  String get navigationMain => 'داشبورد';

  @override
  String get generalSettings => 'تنظیمات';

  @override
  String get no => 'نه';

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

    return '$percString از $of\n\n\n\n\n\n';
  }

  @override
  String get settingsDialogDebugInfo =>
      'می‌توانید گزارش‌های اشکال‌زدایی را در اینجا فعال و ارسال کنید. اینها تأثیر بدی بر عملکرد دارند، بنابراین لطفاً آنها را فعال نکنید مگر اینکه به شما توصیه شده باشد. غیرفعال کردن گزارش، گزارش ذخیره شده را حذف می کند.\n';

  @override
  String get settingsDialogDebugMailCreate => 'ایجاد ایمیل\n';

  @override
  String get settingsDialogDebugMailDisclaimer =>
      '\nهشدار: یک پیش‌نویس ایمیل با پیوست فایل گزارش (به فرمت متنی) باز می‌شود. گزارش‌ها ممکن است اطلاعات حساسی را مانند نام میزبان نمونه Firefly شما (هرچند که سعی در ثبت اطلاعات محرمانه مانند کلید API نداریم) شامل شوند. لطفاً با دقت گزارش را مطالعه کرده و هرگونه اطلاعاتی که نمی‌خواهید به اشتراک بگذارید و/یا با موضوع گزارش مرتبط نیست را سانسور کنید.\n\nلطفاً قبل از ارسال هرگونه گزارش، توافق قبلی را از طریق ایمیل/گیت‌هاب برای انجام این کار داشته باشید. هرگونه گزارشی که بدون در نظر گرفتن متن مناسبی برای حریم خصوصی ارسال شود، توسط من به دلایل حفظ حریم خصوصی حذف خواهد شد.هرگز گزارش را بدون سانسور مطلق به گیت‌هاب یا جای دیگری آپلود نکنید.\n\n\n\n\n';

  @override
  String get settingsDialogDebugSendButton => 'ارسال گزارش از طریق ایمیل\n';

  @override
  String get settingsDialogDebugTitle => 'گزارش اشکالات';

  @override
  String get settingsDialogLanguageTitle => 'انتخاب زبان';

  @override
  String get settingsDialogThemeTitle => 'انتخاب تم';

  @override
  String get settingsFAQ => 'سوالات متداول';

  @override
  String get settingsFAQHelp =>
      'در مرورگر باز می‌شود. فقط به زبان انگلیسی موجود است.';

  @override
  String get settingsLanguage => 'زبان';

  @override
  String get settingsLockscreen => 'صفحه قفل';

  @override
  String get settingsLockscreenHelp => 'Require authentication on app startup';

  @override
  String get settingsLockscreenInitial =>
      'لطفاً برای فعال کردن صفحه قفل، احراز هویت کنید.\n';

  @override
  String get settingsNLDescription =>
      'این سرویس به شما امکان می‌دهد جزئیات تراکنش را از اعلان‌های فشار دریافتی دریافت کنید. علاوه بر این، می‌توانید یک حساب پیش فرض را انتخاب کنید که تراکنش باید به آن اختصاص یابد - اگر مقداری تنظیم نشده باشد، سعی می‌کند یک حساب از اعلان استخراج کند.\n';

  @override
  String get settingsNLPermissionNotGranted => 'مجوز داده نشد';

  @override
  String get settingsNLPermissionRequestFailure =>
      'Notification permission settings could not be opened.';

  @override
  String get settingsNLServiceChecking => 'در حال بررسی وضعیت...';

  @override
  String get settingsNLServiceCheckingTitle => 'Checking notification access';

  @override
  String settingsNLServiceCheckingError(String error) {
    return 'خطا در بررسی وضعیت: $error\n';
  }

  @override
  String get settingsNLServiceUnavailableTitle => 'Status unavailable';

  @override
  String get settingsNLAccessNeededTitle => 'Notification access needed';

  @override
  String get settingsNLAccessNeededDescription =>
      'Grant notification access so Waterfly can read supported notifications.';

  @override
  String get settingsNLOnboardingTitle => 'Set up notification processing';

  @override
  String get settingsNLOnboardingDescription =>
      'Android grants notification access to Waterfly, but Waterfly only processes applications you register. You can disable access at any time in Android settings.';

  @override
  String get settingsNLOnboardingAction => 'Enable notification access';

  @override
  String get settingsNLPostPermissionTitle => 'Allow Waterfly notifications';

  @override
  String get settingsNLPostPermissionDescription =>
      'Allow Waterfly to show transaction prompts and notify you when automatic processing needs attention.';

  @override
  String get settingsNLPostPermissionAction => 'Allow notifications';

  @override
  String get settingsNLAccessEnabledTitle => 'Notification access enabled';

  @override
  String get settingsNLAccessEnabledDescription =>
      'Waterfly can listen for supported notifications.';

  @override
  String get settingsNLListenerStoppedTitle => 'Listener service stopped';

  @override
  String get settingsNLListenerStoppedDescription =>
      'Open Android notification access settings and re-enable Waterfly.';

  @override
  String get settingsNLServiceRunning => 'سرویس در حال اجرا است.\n';

  @override
  String get settingsNLServiceStatus => 'وضعیت سرویس\n';

  @override
  String get settingsNLServiceStopped => 'سرویس متوقف شده است.\n';

  @override
  String get settingsNotificationListener => 'سرویس شنونده اعلان\n';

  @override
  String get settingsServerConnection => 'اتصال به سرور';

  @override
  String get settingsServerConnectionUpdated => 'تنظیمات اتصال به‌روزرسانی شد.';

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
  String get settingsTheme => 'تم برنامه\n';

  @override
  String get settingsThemeDynamicColors => 'رنگ‌های پویا';

  @override
  String settingsThemeValue(String theme) {
    String _temp0 = intl.Intl.selectLogic(theme, {
      'dark': 'حالت تاریک',
      'light': 'حالت روشن',
      'other': 'پیش‌فرض سیستم',
    });
    return '$_temp0';
  }

  @override
  String get settingsUseServerTimezone => 'از منطقه زمانی سرور استفاده کنید\n';

  @override
  String get settingsUseServerTimezoneHelp =>
      'نمایش همه زمان‌ها در منطقه زمانی سرور. این رفتار رابط وب را تقلید می کند.\n';

  @override
  String get settingsVersion => 'نسخه نرم افزاز';

  @override
  String get settingsVersionChecking => 'چک کردن…';

  @override
  String get tagNone => '<no tag>';

  @override
  String get transactionAttachments => 'پیوست ها';

  @override
  String get transactionDeleteConfirm =>
      'آیا مطمئن هستید که می خواهید این تراکنش را حذف کنید؟\n';

  @override
  String get transactionDialogAttachmentsDelete => 'حذف پیوست\n';

  @override
  String get transactionDialogAttachmentsDeleteConfirm =>
      'آیا مطمئن هستید که می خواهید این پیوست را حذف کنید؟\n';

  @override
  String get transactionDialogAttachmentsErrorDownload => 'فایل دانلود نشد\n';

  @override
  String transactionDialogAttachmentsErrorOpen(String error) {
    return 'فایل باز نشد: $error\n';
  }

  @override
  String transactionDialogAttachmentsErrorUpload(String error) {
    return 'فایل آپلود نشد: $error\n';
  }

  @override
  String get transactionDialogAttachmentsTitle => 'پیوست ها';

  @override
  String get transactionDialogBillNoBill => 'بدون صورتحساب\n';

  @override
  String get transactionDialogBillTitle => 'پیوند به بیل\n';

  @override
  String get transactionDialogCurrencyTitle => 'واحد پول را انتخاب کنید\n';

  @override
  String get transactionDialogPiggyNoPiggy => 'بدون قلک';

  @override
  String get transactionDialogPiggyTitle => 'اتصال به قلک';

  @override
  String get transactionDialogTagsAdd => 'افزودن برچسب';

  @override
  String get transactionDialogTagsHint => 'جستجو/افزودن برچسب\n';

  @override
  String get transactionDialogTagsTitle => 'برچسب ها را انتخاب کنید';

  @override
  String get transactionDuplicate => 'کپی کردن';

  @override
  String get transactionErrorInvalidAccount => 'حساب نامعتبر';

  @override
  String get transactionErrorInvalidBudget => 'بودجه نامعتبر\n';

  @override
  String get transactionErrorNoAccounts => 'لطفاً ابتدا حساب‌ها را وارد کنید.';

  @override
  String get transactionErrorNoAssetAccount =>
      'لطفاً یک حساب دارایی انتخاب کنید.';

  @override
  String get transactionErrorTitle => 'لطفا عنوان بفرمایید\n';

  @override
  String get transactionFormLabelAccountDestination => 'حساب مقصد\n';

  @override
  String get transactionFormLabelAccountForeign => 'حساب خارجی\n';

  @override
  String get transactionFormLabelAccountOwn => 'حساب شخصی\n';

  @override
  String get transactionFormLabelAccountSource => 'حساب منبع\n';

  @override
  String get transactionFormLabelNotes => 'یادداشت';

  @override
  String get transactionFormLabelTags => 'برچسب ها';

  @override
  String get transactionFormLabelTitle => 'عنوان معامله\n';

  @override
  String get transactionSplitAdd => 'اضافه کردن تراکنش تقسیم\n';

  @override
  String get transactionSplitChangeCurrency => 'ارز تقسیم شده را تغییر دهید\n';

  @override
  String get transactionSplitChangeDestinationAccount =>
      'تغییر حساب مقصد تفکیک';

  @override
  String get transactionSplitChangeSourceAccount => 'تغییر حساب مبدأ تفکیک';

  @override
  String get transactionSplitChangeTarget => 'تغییر حساب هدف تقسیم شده\n';

  @override
  String get transactionSplitDelete => 'حذف تقسیم\n';

  @override
  String get transactionTitleAdd => 'افزودن تراکنش';

  @override
  String get transactionTitleDelete => 'حذف تراکنش\n';

  @override
  String get transactionTitleEdit => 'ویرایش تراکنش\n';

  @override
  String get transactionTypeDeposit => 'سپرده';

  @override
  String get transactionTypeTransfer => 'انتقال';

  @override
  String get transactionTypeWithdrawal => 'درخواست برداشت';

  @override
  String notificationsRuleActionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count actions',
      one: '1 action',
      zero: 'No actions',
    );
    return '$_temp0';
  }

  @override
  String get notificationsRuleAppliesWhenTitle => 'Applies when';

  @override
  String get notificationsRuleAppliesWhenDescription =>
      'Rules are checked from top to bottom. This rule is selected when every condition below matches.';

  @override
  String get notificationsRuleAlwaysMatches =>
      'No conditions: this rule always matches.';

  @override
  String get notificationsRuleAlwaysActionsTitle => 'Always executed actions';

  @override
  String get notificationsRuleOptionsHeading => 'Options';

  @override
  String get notificationsRuleOptionsDescription =>
      'Choose what happens when this rule matches.';

  @override
  String get notificationsRuleOutcome => 'When this rule matches';

  @override
  String get notificationsRuleModeUseApplication => 'Use app setting';

  @override
  String notificationsRuleModeUseApplicationDescription(String mode) {
    return 'Follow the application setting. Currently: $mode.';
  }

  @override
  String get notificationsRuleModePrompt => 'Prompt for creation';

  @override
  String get notificationsRuleModePromptDescription =>
      'Review the resolved transaction before creating it.';

  @override
  String get notificationsRuleModeAutomatic => 'Create automatically';

  @override
  String get notificationsRuleModeAutomaticDescription =>
      'Create the transaction immediately when all required details are available.';

  @override
  String get notificationsRuleModeIgnore => 'Ignore notification';

  @override
  String get notificationsRuleModeIgnoreDescription =>
      'Stop processing without creating or prompting for a transaction.';

  @override
  String get notificationsRuleAutomaticReadyTitle =>
      'Transaction will be created automatically';

  @override
  String get notificationsRuleAutomaticReadyMessage =>
      'Matching notifications will create a transaction without prompting.';

  @override
  String get notificationsRuleAutomaticIncompleteTitle =>
      'Automatic creation needs more information';

  @override
  String get notificationsRuleIgnoredTitle => 'Notification will be ignored';

  @override
  String get notificationsRuleIgnoredMessage =>
      'When this rule matches, Waterfly will stop processing the notification.';

  @override
  String get notificationsRuleIgnoredListStatus =>
      'Matching notifications are ignored.';

  @override
  String get notificationsRulePromptListStatus =>
      'Always prompts before creating a transaction.';

  @override
  String get notificationsRuleAutomaticListStatus =>
      'Creates matching transactions automatically.';

  @override
  String get notificationsHistoryIgnoredTitle => 'Notification ignored';

  @override
  String get notificationsHistoryIgnoredMessage =>
      'A matching rule stopped notification processing.';

  @override
  String get notificationsHistoryEditIgnoredRule => 'Edit ignored rule';

  @override
  String get notificationsRuleAlwaysActionsDescription =>
      'Run whenever this rule is selected, before matching conditional actions.';

  @override
  String get notificationsRuleConditionalActionsTitle => 'Conditional actions';

  @override
  String get notificationsRuleConditionalActionsDescription =>
      'Every matching group runs from top to bottom. Later values override earlier ones.';

  @override
  String get notificationsRuleNoConditionalActions => 'No conditional actions';

  @override
  String get notificationsRuleAddConditionalActions => 'Add conditional action';

  @override
  String get notificationsRuleConditionalActionName =>
      'Conditional action name';

  @override
  String get notificationsRuleNameConditionalActionDescription =>
      'Give this conditional action a clear name.';

  @override
  String get notificationsRuleConditionalActionOptions =>
      'Conditional action options';

  @override
  String get notificationsRuleRenameConditionalActionTitle =>
      'Rename conditional action';

  @override
  String get notificationsRuleRenameConditionalActionDescription =>
      'Choose a name that describes when these actions run.';

  @override
  String get notificationsRuleRemoveConditionalActionTitle =>
      'Remove conditional action?';

  @override
  String notificationsRuleRemoveConditionalActionDescription(String name) {
    return '\"$name\" and all of its conditions and actions will be removed.';
  }

  @override
  String get notificationsRuleConditionalGroupWhenTitle => 'Applies when';

  @override
  String get notificationsRuleConditionalGroupWhenDescription =>
      'This group runs when every condition below matches the notification or extracted values.';

  @override
  String get notificationsRuleConditionalGroupNoConditions =>
      'No conditions defined. This conditional action will not run.';

  @override
  String get notificationsRuleConditionalGroupNoActions =>
      'No actions defined. This conditional action will not change the transaction.';

  @override
  String get notificationsRuleConditionalGroupNeedsConditionsMessage =>
      'Add at least one condition so this conditional action only runs when it should.';

  @override
  String get notificationsRuleConditionalGroupNeedsActionsMessage =>
      'Add at least one action so this conditional action can change the transaction.';

  @override
  String get notificationsRuleActionsDescription =>
      'Choose which transaction fields this rule sets when its conditions match.';

  @override
  String get notificationsRuleActionsTitle => 'Actions';

  @override
  String get notificationsRuleAddCondition => 'Add condition';

  @override
  String notificationsRuleConditionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count conditions',
      one: '1 condition',
      zero: 'No conditions',
    );
    return '$_temp0';
  }

  @override
  String notificationsRuleConditionCapture(String capture) {
    return 'Capture: $capture';
  }

  @override
  String notificationsRuleConditionCaptures(String captures) {
    return 'Captures: $captures';
  }

  @override
  String get notificationsRuleMatches => 'Matches';

  @override
  String get notificationsRuleDoesNotMatch => 'Does not match';

  @override
  String get notificationsRuleCouldNotEvaluate => 'Could not evaluate';

  @override
  String get notificationsRuleSampleValueLabel => 'Sample value: ';

  @override
  String get notificationsRuleLeftSampleValueLabel => 'Left value: ';

  @override
  String get notificationsRuleRightSampleValueLabel => 'Right value: ';

  @override
  String notificationsRuleConditionMatchSummary(int matched, int total) {
    return '$matched of $total match';
  }

  @override
  String notificationsRuleConditionUnresolvedSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count could not be evaluated',
      one: '1 could not be evaluated',
    );
    return '$_temp0';
  }

  @override
  String notificationsRuleNestedConditionResult(String result) {
    return 'Nested condition: $result';
  }

  @override
  String get notificationsRuleConditionsDescription =>
      'This rule runs only when every condition matches.';

  @override
  String get notificationsRuleConditionsTitle => 'Conditions';

  @override
  String get notificationsRuleDelete => 'Delete';

  @override
  String get notificationsRuleDeleteDescription =>
      'This rule, including its conditions and actions, will be removed.';

  @override
  String get notificationsRuleDeleteTitle => 'Delete rule?';

  @override
  String get notificationsRuleEditTestNotification => 'Edit test notification';

  @override
  String get notificationsRuleEnterTestMode => 'Enter test mode';

  @override
  String get notificationsRuleExitTestMode => 'Exit test mode';

  @override
  String get notificationsRuleNeedsSetup => 'Needs setup';

  @override
  String get notificationsRuleNeedsSetupMessage =>
      'Complete or fix the rule\'s actions before it can produce a valid transaction.';

  @override
  String get notificationsRuleNoActions => 'No actions defined.';

  @override
  String get notificationsRuleNoConditions =>
      'No conditions: this rule always runs.';

  @override
  String get notificationsRuleOptions => 'Rule options';

  @override
  String get notificationsRulePredefinedActionsDescription =>
      'Review how notification values fill transaction fields. Firefly-linked fields, such as currency, can use existing Firefly entries.';

  @override
  String get notificationsRuleRemove => 'Remove';

  @override
  String notificationsRuleRemoveActionDescription(String name) {
    return 'This action will no longer set a transaction field when \"$name\" runs.';
  }

  @override
  String get notificationsRuleRemoveActionTitle => 'Remove action?';

  @override
  String notificationsRuleRemoveConditionDescription(String name) {
    return 'This condition will no longer control when \"$name\" runs.';
  }

  @override
  String get notificationsRuleRemoveConditionTitle => 'Remove condition?';

  @override
  String get notificationsRuleRename => 'Rename';

  @override
  String get notificationsRuleNeedsReview => 'Needs review';

  @override
  String get notificationsRuleNeedsReviewMessage =>
      'Review the suggested transaction field mappings before using this rule.';

  @override
  String get notificationsConditionalActionsNeedReviewMessage =>
      'Review conditional actions marked Needs review and any suggested field mappings before using this rule.';

  @override
  String get notificationsRuleTestModeMessage =>
      'Values and availability below are evaluated against the current sample notification.';

  @override
  String get notificationsRuleSampleNotification => 'Sample notification';

  @override
  String get notificationsRuleSampleDescription =>
      'Fine-tune the sample for this rule while keeping the definition sample available throughout the definition.';

  @override
  String get notificationsRuleHistorySampleDescription =>
      'This temporary sample shows the notification selected from history.';

  @override
  String get notificationsRuleHistoryTestModeTitle =>
      'Testing this notification';

  @override
  String get notificationsRuleHistoryTestModeMessage =>
      'This rule is open in test mode using the notification selected from history. The sample is read-only and will not be saved. Save the rule to keep only your rule changes.';

  @override
  String get notificationsConditionalActionSampleDescription =>
      'Fine-tune the sample for this conditional action while keeping the rule sample available to the rest of the rule.';

  @override
  String get notificationsUseDefinitionSample => 'Use definition sample';

  @override
  String get notificationsUseRuleSample => 'Use rule sample';

  @override
  String get notificationsRuleAddAction => 'Add action';

  @override
  String get notificationsRuleTestMode => 'Test mode';

  @override
  String get notificationsRuleTransactionDetails => 'Transaction details';

  @override
  String get notificationsRuleActionOptions => 'Action options';

  @override
  String get notificationsRuleAddOptionalField => 'Add optional field';

  @override
  String get notificationsRuleAddTags => 'Add tag(s)';

  @override
  String get notificationsRuleAdjustableMappings => 'Adjustable mappings';

  @override
  String get notificationsRuleAdjustableMappingsDescription =>
      'Resolve any ambiguous mappings, and add or remove optional transaction fields.';

  @override
  String get notificationsRuleAllConditionsMatch => 'All conditions match';

  @override
  String get notificationsRuleAlreadyAdded => 'Already added.';

  @override
  String get notificationsRuleAnyConditionMatches => 'Any condition matches';

  @override
  String notificationsRuleChooseExtractorMatch(int count, String extractor) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Choose one of the $count matches from \"$extractor\".',
      one: 'Choose the match from \"$extractor\".',
      zero: 'No matches are available from \"$extractor\".',
    );
    return '$_temp0';
  }

  @override
  String get notificationsRuleChooseMatchingCurrency =>
      'Choose a matching Firefly currency.';

  @override
  String get notificationsRuleChooseMatchingCurrencyBeforeReview =>
      'Choose a matching Firefly currency before marking this mapping as done.';

  @override
  String get notificationsRuleConditionDoesNotMatch =>
      'Condition does not match';

  @override
  String get notificationsRuleConditionOptions => 'Condition options';

  @override
  String notificationsRuleDeletedCaptureExtractor(String name) {
    return 'The extractor used by \"$name\" was deleted.';
  }

  @override
  String get notificationsRuleDeletedExtractor => 'Deleted extractor';

  @override
  String get notificationsRuleDeleteCondition => 'Delete condition';

  @override
  String get notificationsRuleEdit => 'Edit';

  @override
  String get notificationsRuleDuplicate => 'Duplicate';

  @override
  String get notificationsRuleCopy => 'Copy';

  @override
  String get notificationsRuleCopyingCondition => 'Copying condition';

  @override
  String get notificationsRuleLeaveCopyingConditionTitle =>
      'Leave while copying a condition?';

  @override
  String get notificationsRuleLeaveCopyingConditionDescription =>
      'The copy hasn\'t been pasted. Leaving will cancel it.';

  @override
  String get notificationsRuleLeaveCopyingConditionDirty =>
      'The copy hasn\'t been pasted. Leaving will cancel it and discard your unsaved changes.';

  @override
  String get notificationsRuleLeaveMovingConditionTitle =>
      'Leave while moving a condition?';

  @override
  String get notificationsRuleLeaveMovingConditionDescription =>
      'The condition hasn\'t been moved. Leaving will cancel the move.';

  @override
  String get notificationsRuleLeaveMovingConditionDirty =>
      'The condition hasn\'t been moved. Leaving will cancel the move and discard your unsaved changes.';

  @override
  String get notificationsRuleLeavePage => 'Leave page';

  @override
  String get notificationsRuleStayHere => 'Stay here';

  @override
  String get notificationsRuleMove => 'Move';

  @override
  String get notificationsRuleMovingCondition => 'Moving condition';

  @override
  String get notificationsRuleSelectMoveDestination => 'Select a destination.';

  @override
  String get notificationsRuleMoveHere => 'Move here';

  @override
  String get notificationsRulePaste => 'Paste';

  @override
  String get notificationsRulePasteHere => 'Paste here';

  @override
  String get notificationsRuleEditCurrencyMapping => 'Edit currency mapping';

  @override
  String get notificationsRuleFixedMappings => 'Fixed mappings';

  @override
  String get notificationsRuleFixedMappingsDescription =>
      'These mappings are managed by Basic mode and cannot be edited here.';

  @override
  String get notificationsRuleSampleValueIssuesTitle => 'Sample value issues';

  @override
  String get notificationsRuleSampleValueIssuesDescription =>
      'These values are required by this rule or its inherited actions but could not be resolved from the sample notification.';

  @override
  String get notificationsRuleInheritedFromSharedActions =>
      'Inherited from shared actions';

  @override
  String get notificationsRuleMissingRequiredExtractor =>
      'The required extractor no longer exists.';

  @override
  String get notificationsRuleMissingExtractorTitle => 'Missing extractor';

  @override
  String notificationsRuleMissingCaptureValues(String names) {
    return 'No sample value was captured for: $names.';
  }

  @override
  String notificationsRuleNoCapturedValue(String name) {
    return 'No value captured from \"$name\" in the sample.';
  }

  @override
  String get notificationsRuleRemoveOptionalMapping =>
      'Remove optional mapping';

  @override
  String notificationsRuleSelectedTagCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tags selected',
      one: '1 tag selected',
      zero: 'No tags selected',
    );
    return '$_temp0';
  }

  @override
  String get notificationsRuleSetTransactionTags => 'Set transaction tags';

  @override
  String get notificationsRuleUnsupportedAction => 'Unsupported action.';

  @override
  String get notificationsDefinitionReady => 'Ready';

  @override
  String get notificationsDefinitionDeleteFailure =>
      'The application registration could not be deleted.';

  @override
  String get notificationsDefinitionDelete => 'Delete';

  @override
  String notificationsDefinitionFixDanglingActions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Fix $count actions that reference deleted extractors before saving.',
      one: 'Fix the action that references a deleted extractor before saving.',
      zero: 'No actions reference deleted extractors.',
    );
    return '$_temp0';
  }

  @override
  String get notificationsDefinitionNeedsSetup => 'Needs setup';

  @override
  String get notificationsDefinitionNeedsSetupMessage =>
      'Complete the sample, extractors, rules, and required actions before this application can process notifications.';

  @override
  String notificationsDefinitionNeedsSetupSpecificMessage(String requirements) {
    return 'Finish setting up $requirements before this application can process notifications.';
  }

  @override
  String get notificationsDefinitionSetupRequirementSample =>
      'a sample notification';

  @override
  String get notificationsDefinitionSetupRequirementExtractors =>
      'at least one extractor';

  @override
  String get notificationsDefinitionSetupRequirementRulesOrActions =>
      'at least one rule or shared action';

  @override
  String get notificationsDefinitionSetupRequirementActionFields =>
      'required transaction fields';

  @override
  String notificationsListPair(String first, String second) {
    return '$first and $second';
  }

  @override
  String notificationsListMultiple(String leading, String last) {
    return '$leading, and $last';
  }

  @override
  String get notificationsDefinitionOptions => 'Definition options';

  @override
  String get notificationsDefinitionNeedsReview => 'Needs review';

  @override
  String get notificationsDefinitionNeedsReviewMessage =>
      'Review the suggested transaction field mappings before using this application.';

  @override
  String get notificationsDefinitionConditionalActionsNeedReviewMessage =>
      'Review conditional actions marked Needs review and any suggested field mappings before using this application.';

  @override
  String notificationsDefinitionMigrationNeedsAttention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Imported setup needs attention · $count issues',
      one: 'Imported setup needs attention',
    );
    return '$_temp0';
  }

  @override
  String get notificationsDefinitionMigrationFailedMessage =>
      'Waterfly could not finish importing the previous notification settings.';

  @override
  String get notificationsDefinitionMigrationReviewMessage =>
      'Review the imported notification settings before using this application.';

  @override
  String get notificationsDefinitionMigrationOpenSetupHint =>
      'Open this setup to resolve the migration issues.';

  @override
  String get notificationsDefinitionNotConfiguredMessage =>
      'Waterfly is now listening for notifications from this application. Choose how it should read them.';

  @override
  String get notificationsDefinitionSampleDescription =>
      'Use one representative notification to preview extractors and rules. Enter one manually or use the latest notification received from this application.';

  @override
  String get notificationsDefinitionUseLatestSample =>
      'Use latest recorded notification';

  @override
  String get notificationsDefinitionPickRecentSamples =>
      'Choose from recent notifications';

  @override
  String get notificationsDefinitionRecentSamplesTitle =>
      'Recent notifications';

  @override
  String get notificationsDefinitionRecentSamplesDescription =>
      'Select a notification to prefill the sample fields. You can review and edit it before applying.';

  @override
  String get notificationsDefinitionRecentSamplesRetry => 'Retry';

  @override
  String get notificationsDefinitionLatestSampleUnavailable =>
      'No notification from this application is available yet.';

  @override
  String get notificationsDefinitionLatestSampleLoadFailure =>
      'The latest notification could not be loaded.';

  @override
  String get notificationsSampleTimestamp => 'Sample time';

  @override
  String get notificationsDefinitionSampleNotification => 'Sample notification';

  @override
  String get notificationsDefinitionSave => 'Save definition';

  @override
  String get notificationsDefinitionSaveFailure =>
      'The notification definition could not be saved.';

  @override
  String get notificationsDiscardChangesTitle => 'Discard changes?';

  @override
  String get notificationsDiscardChangesDescription =>
      'Your unsaved changes will be lost.';

  @override
  String get notificationsDiscard => 'Discard';

  @override
  String get notificationsDefinitionNotConfigured => 'Not configured';

  @override
  String get notificationsDefinitionConvert => 'Convert';

  @override
  String get notificationsDefinitionConvertToAdvanced => 'Convert to advanced';

  @override
  String get notificationsDefinitionConvertToAdvancedDescription =>
      'Your existing extractors and rules will be kept and can be edited in Advanced mode.';

  @override
  String get notificationsDefinitionConvertToAdvancedTitle =>
      'Convert to advanced?';

  @override
  String get notificationsDefinitionConvertToBasic => 'Convert to basic';

  @override
  String get notificationsDefinitionConvertToBasicDescription =>
      'Your custom extractors and rules will be replaced with the standard transaction fields and rule used by Basic mode.';

  @override
  String get notificationsDefinitionConvertToBasicTitle => 'Convert to basic?';

  @override
  String get notificationsDefinitionsAddApplication => 'Add application';

  @override
  String get notificationsApplicationsRecoverTitle => 'Choose application';

  @override
  String get notificationsApplicationsRecoverDescription =>
      'Waterfly could not identify the application associated with these imported settings. Choose the installed application that should use this configuration.';

  @override
  String notificationsDefinitionsDeleteDescription(String name) {
    return '$name will no longer process notifications.';
  }

  @override
  String get notificationsDefinitionsDeleteTitle =>
      'Delete application registration?';

  @override
  String get notificationsDefinitionsDuplicate =>
      'This application is already registered.';

  @override
  String get notificationsDefinitionsEmpty =>
      'No apps are configured to process notifications.';

  @override
  String get notificationsDefinitionsEmptyTitle => 'No registered applications';

  @override
  String get notificationsDefinitionsEmptyDescription =>
      'Add an application to choose which notifications Waterfly should turn into transactions.';

  @override
  String get notificationsDefinitionsEmptyDescriptionAccessNeeded =>
      'Add and configure an application now. Waterfly will begin processing its notifications after notification access is enabled.';

  @override
  String get notificationsDefinitionsLoadFailure =>
      'Notification definitions could not be loaded.';

  @override
  String get notificationsDefinitionsMigrationAlertsLoadFailure =>
      'Migration review details could not be loaded.';

  @override
  String get notificationsDefinitionsAutomaticMigrationTitle =>
      'Waiting for a notification';

  @override
  String get notificationsDefinitionsAutomaticMigrationMessage =>
      'When the next notification arrives from an unfinished imported application, Waterfly will use its title and text as a sample to complete the setup automatically. The sample will be stored on this device and can be changed or removed later. You can also finish the setup manually now.';

  @override
  String get notificationsDefinitionsRegisteredApplications =>
      'Registered applications';

  @override
  String get notificationsDefinitionsRegisteredApplicationsDescription =>
      'Manage which apps\' notifications Waterfly processes. Open an app to configure its extractors, rules, and actions.';

  @override
  String get notificationsDefinitionsUnknownApplication =>
      'Unknown application';

  @override
  String get notificationsDefinitionsSaveFailure =>
      'The application registration could not be saved.';

  @override
  String get notificationsAlertsTitle => 'Notification alerts';

  @override
  String get notificationsAlertsDescription =>
      'Review notification processing issues that may require attention. Alerts are grouped by application, and repeated occurrences are combined.';

  @override
  String get notificationsAlertsDismissAll => 'Dismiss all';

  @override
  String get notificationsAlertsLoadFailure =>
      'Notification alerts could not be loaded.';

  @override
  String get notificationsAlertsApplicationNamesLoadFailure =>
      'Application names could not be loaded. Package IDs are shown instead.';

  @override
  String get notificationsAlertsEmpty =>
      'No notification alerts need your attention.';

  @override
  String get notificationsAlertsEmptyTitle => 'All clear';

  @override
  String get notificationsHealthActiveTitle =>
      'Notification processing is paused';

  @override
  String notificationsHealthActiveDescription(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Waterfly could not load your notification setup. $count notifications may have been skipped.',
      one:
          'Waterfly could not load your notification setup. One notification may have been skipped.',
    );
    return '$_temp0';
  }

  @override
  String get notificationsHealthRecoveredTitle =>
      'Notification processing recovered';

  @override
  String notificationsHealthRecoveredDescription(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Processing is working again, but $count notifications may have been skipped.',
      one:
          'Processing is working again, but one notification may have been skipped.',
    );
    return '$_temp0';
  }

  @override
  String get notificationsHealthRetry => 'Retry';

  @override
  String get notificationsHealthReviewSetup => 'Review setup';

  @override
  String get notificationsHealthDismiss => 'Dismiss';

  @override
  String get notificationsHealthRetryFailure =>
      'Notification processing is still unavailable.';

  @override
  String get notificationsHealthDismissFailure =>
      'The recovered processing notice could not be dismissed.';

  @override
  String get notificationsHealthStatusLoadFailure =>
      'Notification processing status could not be loaded.';

  @override
  String get notificationsAlertsDismissFailure =>
      'The alert could not be dismissed.';

  @override
  String get notificationsAlertsDismissed => 'Alert dismissed.';

  @override
  String get notificationsAlertsUndo => 'Undo';

  @override
  String get notificationsAlertsDismissAllTitle => 'Dismiss all alerts?';

  @override
  String notificationsAlertsDismissAllDescription(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count alerts will be dismissed.',
      one: '1 alert will be dismissed.',
      zero: 'No alerts will be dismissed.',
    );
    return '$_temp0';
  }

  @override
  String notificationsAlertsDismissedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count alerts dismissed.',
      one: '1 alert dismissed.',
      zero: 'No alerts dismissed.',
    );
    return '$_temp0';
  }

  @override
  String notificationsAlertsPartiallyDismissed(int dismissed, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      dismissed,
      locale: localeName,
      other: '$dismissed of $total alerts dismissed.',
      one: '1 of $total alerts dismissed.',
      zero: 'No alerts dismissed.',
    );
    return '$_temp0';
  }

  @override
  String notificationsAlertsPartiallyRestored(int restored, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      restored,
      locale: localeName,
      other: '$restored of $total alerts restored.',
      one: '1 of $total alerts restored.',
      zero: 'No alerts restored.',
    );
    return '$_temp0';
  }

  @override
  String get notificationsAlertsRestoreFailure =>
      'The alert could not be restored.';

  @override
  String get notificationsAlertsRuleUnavailable =>
      'The rule is no longer available.';

  @override
  String get notificationsAlertsOpenRuleFailure =>
      'The rule could not be opened.';

  @override
  String get notificationsAlertsSetupUnavailable =>
      'The notification setup is no longer available.';

  @override
  String get notificationsAlertsOpenSetupFailure =>
      'The notification setup could not be opened.';

  @override
  String get notificationsAlertsRuleSaveFailure =>
      'The rule changes could not be saved.';

  @override
  String notificationsAlertsApplicationDetail(String name) {
    return 'App: $name';
  }

  @override
  String notificationsAlertsPackageDetail(String packageId) {
    return 'Package: $packageId';
  }

  @override
  String notificationsAlertsRuleDetail(String name) {
    return 'Rule: $name';
  }

  @override
  String notificationsAlertsActionDetail(String name) {
    return 'Action: $name';
  }

  @override
  String get notificationsAlertsDismiss => 'Dismiss';

  @override
  String get notificationsAlertsOpenRule => 'Open rule';

  @override
  String get notificationsAlertsOpenSetup => 'Open setup';

  @override
  String notificationsAlertsOccurrenceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count occurrences',
      one: '1 occurrence',
      zero: 'No occurrences',
    );
    return '$_temp0';
  }

  @override
  String notificationsAlertsIssueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count issues',
      one: '1 issue',
      zero: 'No issues',
    );
    return '$_temp0';
  }

  @override
  String notificationsAlertsMoreIssues(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more issues',
      one: '1 more issue',
    );
    return '$_temp0';
  }

  @override
  String get notificationsAlertsDismissIssue => 'Dismiss issue';

  @override
  String get notificationsAlertsDismissGroup => 'Dismiss all issues';

  @override
  String get notificationsAlertsKindMigrationFailed => 'Migration failed';

  @override
  String get notificationsAlertsKindMigrationNeedsReview =>
      'Migration needs review';

  @override
  String get notificationsAlertsKindDefinitionInvalid => 'Definition invalid';

  @override
  String get notificationsAlertsKindEvaluationFailed =>
      'Rule evaluation failed';

  @override
  String get notificationsAlertsKindActionFailed => 'Action failed';

  @override
  String get notificationsAlertsKindMissingInput => 'Missing notification data';

  @override
  String get notificationsMigrationAutomaticPausedTitle =>
      'Automatic creation paused';

  @override
  String get notificationsMigrationAutomaticPausedMessage =>
      'Transactions will use Prompt mode until you review the imported setup.';

  @override
  String get notificationsMigrationMissingAccountTitle =>
      'Account required for automatic creation';

  @override
  String get notificationsMigrationMissingAccountMessage =>
      'Choose an account before enabling automatic transaction creation.';

  @override
  String get notificationsMigrationMissingApplicationNameTitle =>
      'Application name unavailable';

  @override
  String get notificationsMigrationMissingApplicationNameMessage =>
      'Waterfly could not identify the application for this imported setup. Open it and choose the installed application that should use this configuration.';

  @override
  String get notificationsMigrationMissingSettingsTitle =>
      'Previous settings unavailable';

  @override
  String get notificationsMigrationMissingSettingsMessage =>
      'No saved configuration was found for this application. Create a new setup manually.';

  @override
  String get notificationsMigrationInvalidRegexTitle =>
      'Imported expression is invalid';

  @override
  String get notificationsMigrationInvalidRegexMessage =>
      'Update or replace the expression before using this setup.';

  @override
  String get notificationsMigrationRegexMismatchTitle =>
      'Expression does not match the sample';

  @override
  String get notificationsMigrationRegexMismatchMessage =>
      'Update the expression or select another sample notification.';

  @override
  String get notificationsMigrationAmbiguousAmountTitle =>
      'Choose the transaction amount';

  @override
  String get notificationsMigrationAmbiguousAmountMessage =>
      'The sample contains more than one monetary value. Select the value that represents the transaction amount.';

  @override
  String get notificationsMigrationAmountNotFoundTitle =>
      'Transaction amount not found';

  @override
  String get notificationsMigrationAmountNotFoundMessage =>
      'Select or configure an extractor for the transaction amount.';

  @override
  String get notificationsMigrationSampleMissingTitle =>
      'Sample notification required';

  @override
  String get notificationsMigrationSampleMissingMessage =>
      'Capture or enter a sample notification to finish this setup.';

  @override
  String get notificationsMigrationCurrencyUnresolvedTitle =>
      'Choose the transaction currency';

  @override
  String get notificationsMigrationCurrencyUnresolvedMessage =>
      'The sample currency could not be matched uniquely. Select the intended Firefly currency.';

  @override
  String get notificationsMigrationConversionFailedTitle =>
      'Previous settings could not be imported';

  @override
  String get notificationsMigrationConversionFailedMessage =>
      'Complete this notification setup manually.';

  @override
  String get notificationsHistoryTitle => 'Recent notifications';

  @override
  String get notificationsHistoryDescription =>
      'Review captured notifications and their processing results. Matched rules and actions reflect what was configured when each notification was processed.';

  @override
  String get notificationsHistoryLoadFailure =>
      'Recent notifications could not be loaded.';

  @override
  String get notificationsHistoryLoadMoreFailure =>
      'Earlier notifications could not be loaded.';

  @override
  String get notificationsHistoryLoadMoreRetry => 'Retry';

  @override
  String get notificationsHistoryScrollToTop => 'Scroll to top';

  @override
  String notificationsHistoryRecordedAlertCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recorded alerts',
      one: '1 recorded alert',
    );
    return '$_temp0';
  }

  @override
  String get notificationsHistoryToday => 'Today';

  @override
  String get notificationsHistoryYesterday => 'Yesterday';

  @override
  String get notificationsHistoryEmpty =>
      'No notifications have been recorded yet.';

  @override
  String get notificationsHistoryEmptyTitle => 'No recent notifications';

  @override
  String get notificationsHistoryEmptyDescription =>
      'Notifications received by Waterfly will appear here.';

  @override
  String get notificationsHistoryCreateRule => 'Create rule';

  @override
  String get notificationsHistoryNoMatchingRuleTitle => 'No matching rule';

  @override
  String get notificationsHistoryRequiresAttentionTitle => 'Require attention';

  @override
  String get notificationsHistoryRequiresAttentionMessage =>
      'The notification is missing data required by its definition.';

  @override
  String get notificationsHistoryUntitledNotification =>
      'Untitled notification';

  @override
  String get notificationsHistoryReviewDefinition => 'Review definition';

  @override
  String get notificationsHistoryNoMatchingRuleMessage =>
      'Create a rule so similar notifications can be processed automatically.';

  @override
  String get notificationsHistoryProcessingFailureTitle =>
      'Could not process notification';

  @override
  String get notificationsHistorySharedActionsTitle =>
      'Transaction fields matched';

  @override
  String get notificationsHistorySharedActionsMessage =>
      'Shared actions can create a transaction from this notification.';

  @override
  String get notificationsHistoryMatchingRuleLabel => 'Matched rule';

  @override
  String get notificationsHistoryMatchingConditionalActionsLabel =>
      'Matched actions';

  @override
  String get notificationsHistoryCreateTransaction => 'Create transaction';

  @override
  String get notificationsHistoryTransactionCreatedTitle =>
      'Transaction created automatically';

  @override
  String get notificationsHistoryTransactionCreatedByUserTitle =>
      'Transaction created from notification';

  @override
  String get notificationsHistoryTransactionCreated => 'Transaction created';

  @override
  String get notificationsHistoryViewTransaction => 'View transaction';

  @override
  String get notificationsHistoryOpenTransactionFailure =>
      'The created transaction could not be opened. It may have been deleted.';

  @override
  String notificationsTransactionAccountUnavailable(String account) {
    return 'The configured account \"$account\" is no longer available. Select an account before saving.';
  }

  @override
  String get notificationsHistoryEditRule => 'Edit rule';

  @override
  String get notificationsHistoryGoToDefinition => 'Go to definition';

  @override
  String get notificationsHistoryOpenDefinitionFailure =>
      'The notification definition could not be opened.';

  @override
  String get notificationsHistoryDefinitionUnavailable =>
      'The notification definition is no longer available.';

  @override
  String get notificationsHistoryActions => 'Actions';

  @override
  String get notificationsHistoryRemoveFromHistory =>
      'Remove from recent history';

  @override
  String get notificationsHistoryRemoveTitle =>
      'Remove notification from history?';

  @override
  String get notificationsHistoryRemoveConfirm =>
      'This removes the notification record from Waterfly. Any Firefly transaction created from it will not be deleted.';

  @override
  String get notificationsHistoryRemoved =>
      'Notification removed from recent history.';

  @override
  String get notificationsHistoryUndo => 'Undo';

  @override
  String get notificationsHistoryRestoreFailure =>
      'The notification could not be restored to recent history.';

  @override
  String get notificationsHistoryRemoveFailure =>
      'The notification could not be removed from recent history.';

  @override
  String get notificationsHistoryRedactedTitle => 'Notification details hidden';

  @override
  String get notificationsHistoryRedactedBody =>
      'Only delivery metadata was stored for this notification.';

  @override
  String get notificationsHistoryTransactionDetailsHidden =>
      'Transaction details hidden';

  @override
  String get notificationsTransactionSummary => 'Transaction summary';

  @override
  String get notificationsTransactionAccounts => 'Accounts';

  @override
  String get notificationsTransactionClassification => 'Classification';

  @override
  String get notificationsTransactionAdditionalDetails => 'Additional details';

  @override
  String get notificationsHistoryRedactedFailureMessage =>
      'Processing failed. Open Alerts for diagnostic details.';

  @override
  String get notificationsHistoryViewAlert => 'View alert';

  @override
  String get notificationsHistoryViewAlerts => 'View alerts';

  @override
  String get notificationsMenuOptions => 'Notification options';

  @override
  String get notificationsMenuRuleSaveFailure => 'The rule could not be saved.';

  @override
  String get notificationsMenuAlerts => 'Alerts';

  @override
  String get notificationsProcessingSettingsTitle =>
      'Notification processing settings';

  @override
  String get notificationsProcessingSettingsLoadFailure =>
      'Notification processing settings could not be loaded.';

  @override
  String get notificationsProcessingSettingsSaveFailure =>
      'Notification processing settings could not be saved.';

  @override
  String get notificationsProcessingConfigurationTitle => 'Backup and restore';

  @override
  String get notificationsProcessingConfigurationDescription =>
      'Export or restore your notification setup and processing preferences.';

  @override
  String get notificationsProcessingCreateBackup => 'Create backup';

  @override
  String get notificationsProcessingCreateBackupDescription =>
      'Export your notification setup and processing preferences with obfuscated data. Recent history and alerts are not included.';

  @override
  String get notificationsProcessingCreateBackupDisabledDescription =>
      'Add at least one application before creating a backup.';

  @override
  String get notificationsProcessingRestoreBackup => 'Restore backup';

  @override
  String get notificationsProcessingRestoreBackupDescription =>
      'Replace your current notification setup and processing preferences with a backup.';

  @override
  String get notificationsProcessingStoredDataTitle =>
      'History and stored data';

  @override
  String get notificationsProcessingStoredDataDescription =>
      'Choose what recent history keeps and how long stored records remain on this device.';

  @override
  String get notificationsProcessingHistoryStorageMode =>
      'Recent notification history';

  @override
  String get notificationsProcessingHistoryStorageModeDescription =>
      'Choose whether recent history keeps full notification content, metadata only, or nothing.';

  @override
  String get notificationsProcessingHistoryStorageDisabled => 'Disabled';

  @override
  String get notificationsProcessingHistoryStorageMetadata => 'Metadata only';

  @override
  String get notificationsProcessingHistoryStorageFull => 'Full';

  @override
  String get notificationsProcessingHistoryRetention => 'History retention';

  @override
  String get notificationsProcessingHistoryRetentionDescription =>
      'Automatically remove recent notification records older than this period.';

  @override
  String get notificationsProcessingRetentionSevenDays => '7 days';

  @override
  String get notificationsProcessingRetentionThirtyDays => '30 days';

  @override
  String get notificationsProcessingRetentionNinetyDays => '90 days';

  @override
  String get notificationsProcessingRetentionForever => 'Forever';

  @override
  String get notificationsProcessingClearHistory => 'Clear recent history';

  @override
  String get notificationsProcessingClearHistoryDescription =>
      'Delete all recent notification records.';

  @override
  String get notificationsProcessingClearAlerts => 'Clear processing alerts';

  @override
  String get notificationsProcessingClearAlertsDescription =>
      'Delete all current processing alerts.';

  @override
  String get notificationsProcessingClearStoredDataTitle =>
      'Clear history and alerts';

  @override
  String get notificationsProcessingOffboardingTitle =>
      'Notification access and setup';

  @override
  String get notificationsProcessingOffboardingDescription =>
      'Manage Waterfly\'s Android notification access or remove the saved notification setup.';

  @override
  String get notificationsProcessingOpenAccessSettings =>
      'Open notification access settings';

  @override
  String get notificationsProcessingOpenAccessSettingsDescription =>
      'Review or revoke Waterfly\'s notification access in Android settings.';

  @override
  String get notificationsProcessingRemoveSetup => 'Remove notification setup';

  @override
  String get notificationsProcessingDeleteRegistrations =>
      'Delete all application registrations';

  @override
  String get notificationsProcessingDeleteRegistrationsDescription =>
      'Delete every registered application and its rules while keeping notification access and processing preferences.';

  @override
  String notificationsProcessingDeleteRegistrationsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Delete $count application registrations?',
      one: 'Delete 1 application registration?',
    );
    return '$_temp0';
  }

  @override
  String get notificationsProcessingDeleteRegistrationsConfirm =>
      'Their rules, recent history, and alerts will also be deleted. Processing preferences and notification access will not change.';

  @override
  String notificationsProcessingRegistrationsDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count application registrations deleted.',
      one: '1 application registration deleted.',
    );
    return '$_temp0';
  }

  @override
  String notificationsProcessingRegistrationsDeletedCleanupFailure(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count application registrations deleted, but their related history or alerts could not be completely cleared.',
      one:
          '1 application registration deleted, but its related history or alerts could not be completely cleared.',
    );
    return '$_temp0';
  }

  @override
  String get notificationsProcessingRemoveSetupDescription =>
      'Delete saved apps, rules, recent history, and alerts, then reset processing preferences.';

  @override
  String get notificationsProcessingRemoveSetupGroupTitle =>
      'Remove saved setup';

  @override
  String get notificationsProcessingSaveFileTitle =>
      'Save notification processing file';

  @override
  String get notificationsProcessingExportCancelled => 'Export cancelled.';

  @override
  String get notificationsProcessingBackupComplete =>
      'Notification processing backup created.';

  @override
  String get notificationsProcessingRestoreBackupTitle =>
      'Restore notification processing backup?';

  @override
  String notificationsProcessingRestoreBackupConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'This backup contains $count definitions. It will replace your current setup and processing settings.',
      one:
          'This backup contains 1 definition. It will replace your current setup and processing settings.',
      zero:
          'This backup contains no definitions. It will replace your current setup and processing settings.',
    );
    return '$_temp0';
  }

  @override
  String get notificationsProcessingRestoreBackupComplete =>
      'Notification processing backup restored.';

  @override
  String get notificationsProcessingClearHistoryTitle =>
      'Clear recent notification history?';

  @override
  String get notificationsProcessingClearHistoryConfirm =>
      'All stored recent notification records will be deleted.';

  @override
  String get notificationsProcessingHistoryCleared =>
      'Recent notification history cleared.';

  @override
  String get notificationsProcessingClearAlertsTitle =>
      'Clear notification alerts?';

  @override
  String get notificationsProcessingClearAlertsConfirm =>
      'All processing alerts will be deleted.';

  @override
  String get notificationsProcessingAlertsCleared =>
      'Notification alerts cleared.';

  @override
  String get notificationsProcessingRemoveSetupTitle =>
      'Remove notification setup?';

  @override
  String get notificationsProcessingRemoveSetupConfirm =>
      'Definitions, recent history, alerts, and processing settings will be removed. Android settings will open next so you can turn off Waterfly\'s notification access.';

  @override
  String get notificationsProcessingRemoveSetupComplete =>
      'Notification setup removed. Turn off Waterfly in Android notification access settings to stop listener access.';

  @override
  String get notificationsProcessingRemoveSetupCompleteNoSettings =>
      'Notification setup removed. Open Android notification access settings to turn off listener access.';

  @override
  String get notificationsProcessingAccessSettingsOpenFailure =>
      'Notification access settings could not be opened.';

  @override
  String get notificationsProcessingActionFailure =>
      'The notification processing action could not be completed.';

  @override
  String get notificationsExtractorActions => 'Extractor actions';

  @override
  String get notificationsEditDetails => 'Edit details';

  @override
  String get notificationsDescriptionOptional => 'Description (optional)';

  @override
  String get notificationsExtractorDelete => 'Delete';

  @override
  String get notificationsExtractorInvalidPattern => 'Invalid pattern';

  @override
  String get notificationsExtractorInvalidPatternMessage =>
      'Fix the regular expression before this extractor can provide values.';

  @override
  String get notificationsExtractorInputTooLong => 'Sample is too long';

  @override
  String notificationsExtractorInputTooLongMessage(int maximumLength) {
    return 'Regular expression extractors can safely evaluate up to $maximumLength characters. Use a shorter sample or simplify the source notification.';
  }

  @override
  String get notificationsExtractorInputSource => 'Input source';

  @override
  String get notificationsExtractorInputTitle => 'Notification title';

  @override
  String get notificationsExtractorInputBody => 'Notification body';

  @override
  String get notificationsExtractorReadFrom => 'Read from';

  @override
  String get notificationsExtractorPerformanceWarning => 'Pattern may be slow';

  @override
  String get notificationsExtractorPerformanceWarningMessage =>
      'Nested or repeated broad matching can delay notification processing. Test this pattern with representative notifications before enabling automation.';

  @override
  String get notificationsExtractorNoSampleMatch => 'No sample match';

  @override
  String get notificationsExtractorNoSampleMatchMessage =>
      'This extractor does not find a value in the current sample notification.';

  @override
  String get notificationsClearText => 'Clear text';

  @override
  String get notificationsExtractorSampleNotification => 'Sample notification';

  @override
  String get notificationsExtractorSampleDescription =>
      'Fine-tune the sample for this extractor while keeping the definition sample available to other extractors and rules.';

  @override
  String get notificationsExtractorDeleteTitle => 'Delete extractor?';

  @override
  String notificationsExtractorDeleteDescription(String name) {
    return '\"$name\" will be removed. Rules using its captured values may need updating.';
  }

  @override
  String get notificationsExtractorRenameTitle => 'Rename extractor';

  @override
  String get notificationsExtractorRenameDescription =>
      'Choose a name that identifies this extractor in rules.';

  @override
  String get notificationsExtractorEditDetailsTitle => 'Edit extractor details';

  @override
  String get notificationsExtractorEditDetailsDescription =>
      'Use a clear name and optionally describe the value this extractor provides.';

  @override
  String get notificationsExtractorName => 'Extractor name';

  @override
  String get notificationsExtractorSave => 'Save';

  @override
  String get notificationsBack => 'Back';

  @override
  String get notificationsAdd => 'Add';

  @override
  String get notificationsPredefined => 'Predefined';

  @override
  String get notificationsDefinitionAddExtractor => 'Add extractor';

  @override
  String get notificationsDefinitionSelectPredefinedExtractor =>
      'Select predefined extractor';

  @override
  String get notificationsDefinitionNameCustomExtractor =>
      'Name regular expression extractor';

  @override
  String get notificationsDefinitionChooseExtractorType =>
      'Choose a built-in extractor or create one with a regular expression.';

  @override
  String get notificationsDefinitionSelectNotificationField =>
      'Select the notification field to extract.';

  @override
  String get notificationsDefinitionNameExtractorDescription =>
      'Name this extractor before entering its regular expression.';

  @override
  String get notificationsDefinitionPredefinedExtractorDescription =>
      'Use a built-in value such as the notification title, message, or received time.';

  @override
  String get notificationsDefinitionRegularExpressionExtractor =>
      'Regular expression';

  @override
  String get notificationsDefinitionCustomExtractorDescription =>
      'Capture values from the notification with a regular expression.';

  @override
  String get notificationsDefinitionAlreadyAdded => 'Already added.';

  @override
  String notificationsDefinitionApplicationAdded(String applicationName) {
    return '$applicationName is now registered.';
  }

  @override
  String get notificationsUndo => 'Undo';

  @override
  String get notificationsDefinitionCaptureNotificationTitle =>
      'Captures the notification title.';

  @override
  String get notificationsDefinitionCaptureNotificationMessage =>
      'Captures the notification message.';

  @override
  String get notificationsDefinitionCaptureNotificationDate =>
      'Captures the time the notification was received.';

  @override
  String get notificationsDefinitionCaptureAmount =>
      'Captures an amount in the message.';

  @override
  String get notificationsDefinitionCaptureCurrency =>
      'Captures currency before or after an amount.';

  @override
  String get notificationsDefinitionAddRule => 'Add rule';

  @override
  String get notificationsDefinitionNameRuleDescription =>
      'Name this rule before defining when it runs and which fields it sets.';

  @override
  String get notificationsRuleName => 'Rule name';

  @override
  String get notificationsRuleStartFrom => 'Start from';

  @override
  String get notificationsRuleStartFromBlankDescription =>
      'Create an empty rule and configure it from scratch.';

  @override
  String notificationsRuleStartFromRuleDescription(String ruleName) {
    return 'Copy the conditions, actions, and processing mode from $ruleName. The rules remain independent.';
  }

  @override
  String get notificationsRuleBlank => 'Blank rule';

  @override
  String get notificationsDefinitionOptionsHeading => 'Options';

  @override
  String get notificationsDefinitionOptionsDescription =>
      'Choose whether matching notifications create transactions automatically or wait for review.';

  @override
  String get notificationsDefinitionMissingData => 'Missing notification data';

  @override
  String get notificationsDefinitionMissingDataDescription =>
      'Choose what happens when a notification is missing a title or body.';

  @override
  String get notificationsDefinitionMissingDataDialogTitle =>
      'When a notification is missing a title or body';

  @override
  String get notificationsDefinitionMissingDataDialogDescription =>
      'Choose the outcome when a rule cannot evaluate the notification with the available text.';

  @override
  String get notificationsDefinitionMissingDataAttention => 'Require attention';

  @override
  String get notificationsDefinitionMissingDataAttentionDescription =>
      'Record the notification and show which required title, body, or capture was unavailable.';

  @override
  String get notificationsDefinitionMissingDataIgnore => 'Ignore notification';

  @override
  String get notificationsDefinitionMissingDataIgnoreDescription =>
      'Skip processing without creating a prompt or transaction. The event is still recorded in Recent notifications.';

  @override
  String get notificationsDefinitionAdvanced => 'Advanced';

  @override
  String get notificationsDefinitionAllowMetadataOnly =>
      'Allow metadata-only notifications';

  @override
  String get notificationsDefinitionAllowMetadataOnlyDescription =>
      'Allow eligible rules to process notifications where both title and body are empty.';

  @override
  String get notificationsDefinitionCreateAutomatically =>
      'Create transaction automatically';

  @override
  String get notificationsDefinitionCreateAutomaticallyEnabled =>
      'Create a transaction automatically for each matching notification.';

  @override
  String get notificationsDefinitionCreateAutomaticallyDisabled =>
      'Review each matching transaction before it is created.';

  @override
  String get notificationsDefinitionAutomaticRequirementTitle => 'title';

  @override
  String get notificationsDefinitionAutomaticRequirementAmount =>
      'positive amount';

  @override
  String get notificationsDefinitionAutomaticRequirementAccount =>
      'source or destination account';

  @override
  String notificationsDefinitionAutomaticIncomplete(String requirements) {
    return 'Automatic processing is disabled until shared actions provide: $requirements.';
  }

  @override
  String get notificationsDefinitionAutomaticIncompleteTitle =>
      'Automatic creation is incomplete';

  @override
  String get notificationsDefinitionSampleRequired =>
      'Sample notification required';

  @override
  String get notificationsDefinitionEditSample => 'Edit sample notification';

  @override
  String get notificationsDefinitionExtractorsHeading => 'Extractors';

  @override
  String get notificationsDefinitionExtractorsDescription =>
      'Extractors turn notification details, such as title, message, or received time, into values rules can use.';

  @override
  String get notificationsDefinitionNoExtractors => 'No extractors defined';

  @override
  String notificationsDefinitionMatchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count matches',
      one: '1 match',
      zero: 'No matches',
    );
    return '$_temp0';
  }

  @override
  String get notificationsDefinitionRulesHeading => 'Rules';

  @override
  String get notificationsDefinitionRulesOrderDescription =>
      'Rules are checked from top to bottom. The first matching rule handles the notification.';

  @override
  String get notificationsDefinitionRuleShadowsFollowing =>
      'Always applies · Rules below cannot be reached';

  @override
  String get notificationsDefinitionSharedActionsTitle => 'Shared actions';

  @override
  String get notificationsDefinitionSharedActionsDescription =>
      'Shared actions run before each matching rule. Rule actions can override their values.';

  @override
  String get notificationsDefinitionSharedActionsNeedSetupMessage =>
      'Add a shared transaction field here, or go back and create a rule, before this application can process notifications.';

  @override
  String get notificationsDefinitionSharedTransactionFields =>
      'Shared transaction fields';

  @override
  String get notificationsDefinitionNoSharedFields =>
      'No shared fields configured';

  @override
  String get notificationsDefinitionSetTransactionFields =>
      'Set transaction fields';

  @override
  String get notificationsDefinitionNoTransactionFields =>
      'No transaction fields configured';

  @override
  String get notificationsDefinitionBasicActionsDescription =>
      'Set transaction fields for every matching notification.';

  @override
  String get notificationsDefinitionBasicActionsNeedSetupMessage =>
      'Add at least one transaction field before this application can process notifications.';

  @override
  String get notificationsDefinitionPreviewSharedActions => 'Shared actions';

  @override
  String get notificationsDefinitionResolvedTransaction =>
      'Resolved transaction fields';

  @override
  String get notificationsDefinitionResolvedTransactionDescription =>
      'Shows the transaction created from shared actions, always-run actions, and matching conditional actions. Later values override earlier ones.';

  @override
  String get notificationsDefinitionExampleResult => 'Example transaction';

  @override
  String get notificationsDefinitionExampleResultDescription =>
      'This is the transaction Waterfly will create from the sample notification.';

  @override
  String get notificationsDefinitionAdjustSetup => 'Adjust setup';

  @override
  String get notificationsDefinitionShowSimpleView => 'Show simple view';

  @override
  String get notificationsDefinitionSimpleMoreOptionsTitle =>
      'More options are available';

  @override
  String get notificationsDefinitionSimpleMoreOptionsMessage =>
      'Basic mode lets you resolve ambiguous mappings, manage optional fields, and adjust transaction options.';

  @override
  String get notificationsDefinitionSimpleReviewTitle =>
      'This notification needs attention';

  @override
  String get notificationsDefinitionSimpleReviewGuidance =>
      'Waterfly cannot reliably interpret every required value in this sample. Open Basic mode to review the suggested mappings.';

  @override
  String get notificationsDefinitionSwitchToBasicMode => 'Switch to Basic mode';

  @override
  String get notificationsDefinitionSimpleNeedsReviewMessage =>
      'Waterfly needs help interpreting this sample. Review the suggested values in Basic mode before using this application.';

  @override
  String get notificationsConditionalActionResolvedTransactionDescription =>
      'Shows the transaction fields this conditional action resolves from the current sample.';

  @override
  String get notificationsDefinitionNoResolvedTransactionFields =>
      'No transaction fields resolve from this rule.';

  @override
  String get notificationsDefinitionPreviewThisRule => 'This rule';

  @override
  String get notificationsDefinitionPreviewMultipleRules => 'Multiple rules';

  @override
  String notificationsDefinitionPreviewSetBy(String rule) {
    return 'Set by: $rule';
  }

  @override
  String notificationsDefinitionPreviewOverrides(String sources) {
    return 'Overrides: $sources';
  }

  @override
  String get notificationsDefinitionNoRules => 'No rules defined.';

  @override
  String notificationsDefinitionConditionActionCount(
    int conditions,
    int actions,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      conditions,
      locale: localeName,
      other: '$conditions conditions',
      one: '1 condition',
      zero: 'No conditions',
    );
    String _temp1 = intl.Intl.pluralLogic(
      actions,
      locale: localeName,
      other: '$actions actions',
      one: '1 action',
      zero: 'No actions',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String notificationsDefinitionRuleConditionActionGroupCount(
    int conditions,
    int actions,
    int groups,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      conditions,
      locale: localeName,
      other: '$conditions conditions',
      one: '1 condition',
      zero: 'No conditions',
    );
    String _temp1 = intl.Intl.pluralLogic(
      actions,
      locale: localeName,
      other: '$actions always-run actions',
      one: '1 always-run action',
      zero: 'No always-run actions',
    );
    String _temp2 = intl.Intl.pluralLogic(
      groups,
      locale: localeName,
      other: '$groups conditional actions',
      one: '1 conditional action',
    );
    return '$_temp0 · $_temp1 · $_temp2';
  }

  @override
  String get notificationsDefinitionSetupHeading =>
      'Set up notification processing';

  @override
  String get notificationsDefinitionSetupDescription =>
      'Choose how Waterfly reads this app\'s notifications and turns them into transactions.';

  @override
  String get notificationsDefinitionSetupSampleRequired =>
      'Add a sample notification before choosing a setup option.';

  @override
  String get notificationsDefinitionBasic => 'Basic';

  @override
  String get notificationsDefinitionBasicDescription =>
      'Use built-in extractors and standard transaction mappings. Review uncertain values before creating a transaction.';

  @override
  String get notificationsDefinitionSimple => 'Simple';

  @override
  String get notificationsDefinitionSimpleDescription =>
      'Show the transaction produced from the sample and hide the extraction details.';

  @override
  String get notificationsDefinitionAdvancedDescription =>
      'Create your own extractors and rules for full control over how notifications become transactions.';

  @override
  String get notificationsExtractorUsesTitle =>
      'Uses the notification title supplied by the source app.';

  @override
  String get notificationsExtractorUsesMessage =>
      'Uses the notification message supplied by the source app.';

  @override
  String get notificationsExtractorUsesReceivedTime =>
      'Uses the time Android recorded when the notification arrived.';

  @override
  String get notificationsExtractorNotificationTitle => 'Notification title';

  @override
  String get notificationsExtractorNotificationMessage =>
      'Notification message';

  @override
  String get notificationsExtractorDescription => 'Description';

  @override
  String get notificationsExtractorMatches => 'Matches';

  @override
  String get notificationsExtractorPropertyMatchesDescription =>
      'Captured values are highlighted in the matching sample field.';

  @override
  String get notificationsExtractorPattern => 'Pattern';

  @override
  String get notificationsExtractorPatternEditableDescription =>
      'Edit the regular expression and preview matches in the sample notification.';

  @override
  String get notificationsExtractorPatternReadOnlyDescription =>
      'This built-in pattern is managed by Basic mode and cannot be edited here.';

  @override
  String get notificationsExtractorRegularExpression => 'Regular expression';

  @override
  String get notificationsExtractorPatternMatchesDescription =>
      'Regular expression matches are highlighted in the sample notification.';

  @override
  String get notificationsExtractorMatch => 'Match';

  @override
  String notificationsExtractorMatchNumber(int count) {
    return 'Match $count';
  }

  @override
  String get notificationsValueTypeText => 'Text';

  @override
  String get notificationsValueTypeNumber => 'Number';

  @override
  String get notificationsValueTypeCurrency => 'Currency';

  @override
  String get notificationsValueTypeDate => 'Date';

  @override
  String get notificationsValueTypeTime => 'Time';

  @override
  String get notificationsValueTypeDateTime => 'Date and time';

  @override
  String get notificationsCaptureEmpty =>
      'No matching extractor captures are available.';

  @override
  String notificationsCaptureGroupCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count captured groups',
      one: '1 captured group',
      zero: 'No captured groups',
    );
    return '$_temp0';
  }

  @override
  String notificationsCaptureExtractorMatch(String name, int count) {
    return '$name > Match $count';
  }

  @override
  String get notificationsCaptureGroupPrefix => 'Group \"';

  @override
  String notificationsCaptureMatchGroupPrefix(int count) {
    return 'Match $count - Group \"';
  }

  @override
  String get notificationsResolvedValuePrefix => 'Resolved value: \"';

  @override
  String get notificationsRuleRenameTitle => 'Rename rule';

  @override
  String get notificationsRuleRenameDescription =>
      'Choose a name that describes when this rule applies.';

  @override
  String get notificationsRuleEditDetailsTitle => 'Edit rule details';

  @override
  String get notificationsRuleEditDetailsDescription =>
      'Use a clear name and optionally describe when this rule should be used.';

  @override
  String get notificationsUnresolved => 'unresolved';

  @override
  String get notificationsResolvedValueLabel => 'Resolved value: ';

  @override
  String get notificationsLocalizedValueLabel => 'Localized value: ';

  @override
  String get notificationsRuleExtractor => 'Extractor ';

  @override
  String get notificationsRuleExtractorLowercase => 'extractor ';

  @override
  String get notificationsRuleValueSuffix => ' value';

  @override
  String get notificationsConditionExists => 'exists';

  @override
  String get notificationsConditionEquals => 'equals';

  @override
  String get notificationsConditionEqualsNumerically => 'equals numerically';

  @override
  String get notificationsConditionContains => 'contains';

  @override
  String get notificationsConditionGreaterThan => 'is greater than';

  @override
  String get notificationsConditionGreaterThanLabel => 'Greater than';

  @override
  String get notificationsConditionAtLeast => 'is at least';

  @override
  String get notificationsConditionAtLeastLabel => 'At least';

  @override
  String get notificationsConditionLessThan => 'is less than';

  @override
  String get notificationsConditionLessThanLabel => 'Less than';

  @override
  String get notificationsConditionAtMost => 'is at most';

  @override
  String get notificationsConditionAtMostLabel => 'At most';

  @override
  String get notificationsRuleOptionalFieldPrefix => 'Optional field ';

  @override
  String get notificationsRuleSetFieldPrefix => 'Set field ';

  @override
  String get notificationsRuleFromExtractorPrefix => ' from extractor ';

  @override
  String get notificationsRuleToPrefix => ' to ';

  @override
  String get notificationsRuleLiteralValue => 'literal value';

  @override
  String get notificationsRuleFireflySuppliedValue => 'Firefly supplied value';

  @override
  String get notificationsSampleAddTitle => 'Add sample notification';

  @override
  String get notificationsSampleChangeTitle => 'Change sample notification';

  @override
  String get notificationsSampleDescription =>
      'Enter a representative notification title, message, and received time to preview your extractors and rules.';

  @override
  String get notificationsSampleExtractorDescription =>
      'Enter a notification title, message, and received time to test this extractor. This sample applies only to this extractor.';

  @override
  String get notificationsSampleRuleDescription =>
      'Enter a notification title, message, and received time to test this rule. This sample applies to the rule and its conditional actions.';

  @override
  String get notificationsSampleConditionalActionDescription =>
      'Enter a notification title, message, and received time to test this conditional action. This sample applies only to this conditional action.';

  @override
  String get notificationsRuleTestSampleDescription =>
      'Use this notification only to test this rule. It does not change the definition\'s sample notification.';

  @override
  String get notificationsSampleSource => 'Notification source';

  @override
  String get notificationsContinue => 'Continue';

  @override
  String get notificationsApply => 'Apply';

  @override
  String get notificationsApplicationsChooseDescription =>
      'Choose the app whose notifications you want Waterfly to process.';

  @override
  String get notificationsApplicationsLikelySendersDescription =>
      'Suggested apps are shown first. Apps already configured are hidden.';

  @override
  String get notificationsApplicationsSuggestedTitle => 'Suggested apps';

  @override
  String get notificationsApplicationsAllTitle => 'Available apps';

  @override
  String get notificationsApplicationsAvailableDescription =>
      'Apps Waterfly can discover on this device. Registered apps are hidden.';

  @override
  String get notificationsApplicationsSearch => 'Search applications';

  @override
  String get notificationsApplicationsLoadFailure =>
      'Applications could not be loaded.';

  @override
  String get notificationsApplicationsNoSearchMatches =>
      'No applications match your search.';

  @override
  String get notificationsApplicationsSuggestedRegistered =>
      'All suggested applications are already registered.';

  @override
  String get notificationsApplicationsAllRegistered =>
      'All available applications are already registered.';

  @override
  String get notificationsApplicationsNoneSuggested =>
      'No suggested applications are available. Try viewing available apps.';

  @override
  String get notificationsApplicationsNoneInstalled =>
      'No applications are available.';

  @override
  String get notificationsFieldTitle => 'Title';

  @override
  String get notificationsFieldAmount => 'Amount';

  @override
  String get notificationsFieldDate => 'Date';

  @override
  String get notificationsFieldTime => 'Time';

  @override
  String get notificationsFieldSourceAccount => 'Source account';

  @override
  String get notificationsFieldDestinationAccount => 'Destination account';

  @override
  String get notificationsFieldCategory => 'Category';

  @override
  String get notificationsFieldTags => 'Tags';

  @override
  String get notificationsFieldNotes => 'Notes';

  @override
  String get notificationsFieldSubscription => 'Subscription';

  @override
  String get notificationsFieldCurrency => 'Currency';

  @override
  String get notificationsFieldPiggyBank => 'Piggy bank';

  @override
  String get notificationsFieldInvalidAmount => 'Amount must be a number.';

  @override
  String get notificationsFieldInvalidDate => 'Date must be an ISO-8601 date.';

  @override
  String get notificationsFieldInvalidTime =>
      'Time must use HH:mm or HH:mm:ss.';

  @override
  String get notificationsActionSelectField => 'Add action';

  @override
  String notificationsActionSetField(String field) {
    return 'Set $field';
  }

  @override
  String get notificationsActionChooseField =>
      'Choose the transaction field this rule should set.';

  @override
  String get notificationsActionChooseSource =>
      'Choose the value source for this transaction field.';

  @override
  String get notificationsActionExtractorCapture => 'Extractor capture';

  @override
  String get notificationsActionExtractorCaptureDescription =>
      'Use a value captured by an extractor, selected by capture name or match position.';

  @override
  String get notificationsActionLiteralValue => 'Literal value';

  @override
  String get notificationsActionLiteralDescription =>
      'Enter a value to use for every matching notification.';

  @override
  String get notificationsActionBuildText => 'Build text';

  @override
  String get notificationsActionBuildTextDescription =>
      'Combine extractor captures and fixed text in order.';

  @override
  String get notificationsActionBuildTextEmpty =>
      'Add a part to start building the text.';

  @override
  String get notificationsActionBuildTextAddPart => 'Add part';

  @override
  String get notificationsActionBuildTextPreview => 'Preview';

  @override
  String get notificationsActionBuildTextParts => 'Parts';

  @override
  String get notificationsActionBuildTextUnresolved =>
      'Preview unavailable because a capture did not resolve.';

  @override
  String get notificationsActionBuildTextCapturePart => 'Extractor capture';

  @override
  String get notificationsActionBuildTextFixedPart => 'Fixed text';

  @override
  String get notificationsActionBuildTextFixedPrompt => 'Choose fixed text';

  @override
  String get notificationsActionBuildTextCustom => 'Custom text';

  @override
  String get notificationsActionBuildTextSpace => 'Space';

  @override
  String get notificationsActionBuildTextLineBreak => 'Line break';

  @override
  String get notificationsActionBuildTextBlankLine => 'Blank line';

  @override
  String get notificationsActionBuildTextDash => 'Dash';

  @override
  String get notificationsActionBuildTextColon => 'Colon';

  @override
  String get notificationsActionBuildTextMoveUp => 'Move up';

  @override
  String get notificationsActionBuildTextMoveDown => 'Move down';

  @override
  String get notificationsActionSelectFirefly => 'Select from Firefly';

  @override
  String get notificationsActionFireflyDescription =>
      'Choose a value from your existing Firefly data.';

  @override
  String get notificationsActionAlreadySet => 'Already set by this rule.';

  @override
  String get notificationsActionSearchFirefly => 'Search Firefly';

  @override
  String get notificationsTagsRuleDescription =>
      'Choose the tags added to the transaction when this rule runs.';

  @override
  String get notificationsActionTagsLoadFailure => 'Tags could not be loaded.';

  @override
  String get notificationsConditionChooseCategory =>
      'Choose the kind of condition to add.';

  @override
  String get notificationsConditionValueCategory => 'Value condition';

  @override
  String get notificationsConditionValueCategoryDescription =>
      'Check whether a value exists, contains text, or compares with another value.';

  @override
  String get notificationsConditionGroupCategory => 'Condition group';

  @override
  String get notificationsConditionGroupCategoryDescription =>
      'Combine multiple conditions or invert another condition.';

  @override
  String get notificationsConditionChooseValueKind =>
      'Choose how values should be evaluated.';

  @override
  String get notificationsConditionChooseGroupKind =>
      'Choose how nested conditions should be combined.';

  @override
  String notificationsConditionMaximumNestingDescription(int maximumDepth) {
    return 'The maximum of $maximumDepth nested condition levels has been reached. Choose an individual condition, or split complex logic across rules or conditional-action groups.';
  }

  @override
  String get notificationsConditionMergedGroupDescription =>
      'This group is supplied by its parent condition.';

  @override
  String get notificationsRuleFlattenedGroups =>
      'Merged nested condition groups.';

  @override
  String get notificationsConditionExtractorCapture => 'Extractor capture';

  @override
  String get notificationsConditionLiteralValue => 'Literal value';

  @override
  String get notificationsConditionUseCapture =>
      'Use a value captured from the notification.';

  @override
  String get notificationsConditionNoCaptures =>
      'No extractor captures are available for this sample.';

  @override
  String get notificationsConditionChangeToExtractorCapture =>
      'Change to extractor capture';

  @override
  String get notificationsConditionChangeToLiteralValue =>
      'Change to literal value';

  @override
  String get notificationsConditionDeletedExtractor => 'Deleted extractor';

  @override
  String get notificationsConditionNumberValue => 'Number value';

  @override
  String get notificationsConditionDateTimeValue => 'Date and time value';

  @override
  String get notificationsConditionDateValue => 'Date value';

  @override
  String get notificationsConditionTimeValue => 'Time value';

  @override
  String get notificationsConditionTextDescription => 'Enter fixed text.';

  @override
  String get notificationsConditionNumberDescription =>
      'Enter a numeric value.';

  @override
  String get notificationsConditionDateTimeDescription =>
      'Choose a date and time.';

  @override
  String get notificationsConditionDateDescription =>
      'Enter or choose an ISO date.';

  @override
  String get notificationsConditionTimeDescription => 'Enter or choose a time.';

  @override
  String get notificationsConditionAny => 'Any condition matches';

  @override
  String get notificationsConditionAnyDescription =>
      'Require at least one nested condition to match.';

  @override
  String get notificationsConditionAll => 'All conditions match';

  @override
  String get notificationsConditionAllDescription =>
      'Require every nested condition to match.';

  @override
  String get notificationsConditionNot => 'Condition does not match';

  @override
  String get notificationsConditionNotDescription =>
      'Invert a single nested condition.';

  @override
  String get notificationsConditionExistsLabel => 'Value exists';

  @override
  String get notificationsConditionExistsDescription =>
      'Require a value to be available.';

  @override
  String get notificationsConditionEqualsLabel => 'Equals value';

  @override
  String get notificationsConditionEqualsDescription =>
      'Choose exact or numeric comparison.';

  @override
  String get notificationsConditionChooseEqualityMode =>
      'Choose how the values should be compared.';

  @override
  String get notificationsConditionEqualsExactlyLabel => 'Equals exactly';

  @override
  String get notificationsConditionEqualsExactlyDescription =>
      'Compare any two values as text. Formatting and capitalization matter.';

  @override
  String get notificationsConditionEqualsNumericallyLabel =>
      'Equals numerically';

  @override
  String get notificationsConditionEqualsNumericallyDescription =>
      'Compare two numbers after normalizing their decimal separator.';

  @override
  String get notificationsConditionContainsLabel => 'Contains text';

  @override
  String get notificationsConditionComparisonDescription =>
      'Compare two numbers, dates, or times.';

  @override
  String get notificationsConditionSelectNegated =>
      'Choose condition to negate';

  @override
  String get notificationsConditionEdit => 'Edit condition';

  @override
  String get notificationsConditionCompareDescription =>
      'Choose the value to compare with.';

  @override
  String get notificationsConditionValueDescription =>
      'Choose the value this condition evaluates.';

  @override
  String get notificationsConditionEditComparisonValue =>
      'Edit the value to compare with.';

  @override
  String get notificationsConditionEditEvaluatedValue =>
      'Edit the value this condition evaluates.';

  @override
  String get notificationsConditionReview =>
      'Review the condition before applying it.';

  @override
  String get notificationsConditionChooseDateTime => 'Choose date and time';

  @override
  String get notificationsActionBack => 'Back';

  @override
  String get notificationsActionSave => 'Save';

  @override
  String get notificationsActionMatchCurrency => 'Select currency';

  @override
  String get notificationsActionChooseCurrency =>
      'Choose the Firefly currency to use whenever this rule runs.';

  @override
  String get notificationsActionSearchCurrencies => 'Search Firefly currencies';

  @override
  String get notificationsActionCurrenciesLoadFailure =>
      'Firefly currencies could not be loaded.';

  @override
  String get notificationsActionNoValue => 'no value';

  @override
  String notificationsActionExtractedCurrency(String value) {
    return 'Extracted value: \"$value\"';
  }

  @override
  String get notificationsFieldTitleDescription =>
      'The transaction description shown in Firefly.';

  @override
  String get notificationsFieldAmountDescription =>
      'A numeric amount, such as 12.50.';

  @override
  String get notificationsFieldDateDescription =>
      'An ISO date in the form YYYY-MM-DD.';

  @override
  String get notificationsFieldTimeDescription =>
      'A time in the form HH:mm or HH:mm:ss.';

  @override
  String get notificationsFieldSourceAccountDescription =>
      'The account the money is sent from.';

  @override
  String get notificationsFieldDestinationAccountDescription =>
      'The account the money is sent to.';

  @override
  String get notificationsFieldCategoryDescription =>
      'A Firefly category for the transaction.';

  @override
  String get notificationsFieldTagsDescription => 'One or more Firefly tags.';

  @override
  String get notificationsFieldNotesDescription =>
      'Extra information attached to the transaction.';

  @override
  String get notificationsFieldSubscriptionDescription =>
      'A matching Firefly subscription.';

  @override
  String get notificationsFieldCurrencyDescription =>
      'The currency used for the transaction.';

  @override
  String get notificationsFieldPiggyBankDescription =>
      'A Firefly piggy bank to associate.';

  @override
  String get notificationsActionChooseDate => 'Choose date';

  @override
  String get notificationsActionChooseTime => 'Choose time';

  @override
  String get notificationsRuleConditionalGroupActionsDescription =>
      'Run when this group matches. These values override shared and always-run actions, and later groups can override them.';

  @override
  String get notificationsActionNoCurrencies =>
      'No matching Firefly currencies found.';

  @override
  String get notificationsCurrencyResolutionTitle => 'Choose currency matching';

  @override
  String get notificationsCurrencyResolutionDescription =>
      'Choose how Waterfly should match the extracted currency.';

  @override
  String get notificationsCurrencyResolutionFixed => 'Use a selected currency';

  @override
  String get notificationsCurrencyResolutionFixedDescription =>
      'Always use one selected Firefly currency when this rule runs. No extractor is required.';

  @override
  String get notificationsCurrencyResolutionDynamic => 'Match dynamically';

  @override
  String get notificationsCurrencyResolutionDynamicDescription =>
      'Choose an extractor capture, then match its code or symbol against enabled Firefly currencies when the rule runs.';

  @override
  String get notificationsCurrencyResolutionChecking =>
      'Checking this sample value...';

  @override
  String notificationsCurrencyResolutionDynamicMatch(String name, String code) {
    return 'This sample uniquely matches $name ($code).';
  }

  @override
  String get notificationsCurrencyResolutionDynamicUnavailable =>
      'This sample is missing or ambiguous. You can still save the action, but this value would fail during processing.';

  @override
  String get notificationsCurrencyDynamicPreviewTitle =>
      'Review dynamic matching';

  @override
  String get notificationsCurrencyDynamicPreviewDescription =>
      'Review how the current sample resolves. This preview does not prevent saving the action.';

  @override
  String get notificationsCurrencyResolutionDynamicNeedsExtractor =>
      'Add a currency or custom extractor before configuring dynamic matching.';

  @override
  String get notificationsCurrencyDynamicPreviewSuccess => 'Sample resolves';

  @override
  String get notificationsCurrencyDynamicPreviewWarning =>
      'Sample needs attention';

  @override
  String notificationsCurrencyDynamicCardSuccess(
    String captured,
    String code,
    String name,
  ) {
    return '\"$captured\" → $code — $name';
  }

  @override
  String notificationsCurrencyDynamicCardAmbiguous(String captured) {
    return '\"$captured\" → Ambiguous currency; cannot resolve';
  }

  @override
  String notificationsCurrencyDynamicCardUnavailable(String captured) {
    return '\"$captured\" → No enabled currency found';
  }

  @override
  String notificationsCurrencyDynamicCardChecking(String captured) {
    return '\"$captured\" → Checking currency...';
  }

  @override
  String notificationsCurrencyDynamicCardLookupFailure(String captured) {
    return '\"$captured\" → Currency lookup failed; try again';
  }

  @override
  String notificationsCurrencyDynamicOutcomeSuccess(String code, String name) {
    return '$code — $name';
  }

  @override
  String get notificationsCurrencyDynamicOutcomeAmbiguous =>
      'Ambiguous currency; cannot resolve';

  @override
  String get notificationsCurrencyDynamicOutcomeUnavailable =>
      'No enabled currency found';

  @override
  String get notificationsCurrencyDynamicOutcomeChecking =>
      'Checking currency...';

  @override
  String get notificationsCurrencyDynamicOutcomeLookupFailure =>
      'Currency lookup failed; try again';

  @override
  String get notificationsCurrencyFixedCardChecking => 'Checking currency...';

  @override
  String get notificationsCurrencyFixedCardUnavailable =>
      'Configured currency is no longer available in Firefly III';

  @override
  String get notificationsCurrencyFixedCardLookupFailure =>
      'Currency lookup failed; try again';

  @override
  String notificationsCurrencyDynamicPreviewAmbiguous(String captured) {
    return '\"$captured\" matches more than one enabled Firefly currency. Waterfly cannot safely choose between them. To resolve this dynamically, update the enabled currencies in Firefly III so this value has one unique match. You can still save this configuration despite the warning.';
  }

  @override
  String notificationsCurrencyDynamicPreviewUnavailable(String captured) {
    return '\"$captured\" does not match an enabled Firefly currency. Waterfly cannot create or substitute a currency mapping locally. Add or enable the matching currency in Firefly III to resolve this value dynamically. You can still save this configuration for other or future values.';
  }

  @override
  String notificationsCurrencyDynamicPreviewLookupFailure(String captured) {
    return 'Waterfly could not check \"$captured\" against Firefly currencies right now. Verify that Firefly III is available and its currencies can be loaded. You can still save this configuration; Waterfly will try the lookup again when a notification is processed.';
  }
}
