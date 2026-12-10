// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Super Simple Accountant';

  @override
  String get addEntry => 'Add Entry';

  @override
  String get editEntry => 'Edit Entry';

  @override
  String get seeMore => 'See more';

  @override
  String get noDescription => 'No description';

  @override
  String get amountTextFieldHint => 'Amount';

  @override
  String get descriptionTextFieldHint => 'Description (optional)';

  @override
  String get allEntries => 'All Entries';

  @override
  String get categoryDropdownHint => 'Category (optional)';

  @override
  String get categoryLabel => 'Category';

  @override
  String get categoryFoodAndDrinks => 'Food & Drinks';

  @override
  String get categoryShopping => 'Shopping';

  @override
  String get categoryTransport => 'Transport';

  @override
  String get categoryHome => 'Home';

  @override
  String get categoryEntertainment => 'Entertainment';

  @override
  String get categoryHealth => 'Health';

  @override
  String get categoryOther => 'Other';

  @override
  String get exportEntries => 'Export';

  @override
  String get exportFormatTitle => 'Export Entries';

  @override
  String get exportPdfTitle => 'Export as PDF';

  @override
  String get exportPdfSubtitle => 'Formatted summary & transaction table';

  @override
  String get exportCsvTitle => 'Export as CSV';

  @override
  String get exportCsvSubtitle => 'Spreadsheet-ready file for Excel or Numbers';

  @override
  String get exportingEntries => 'Exporting entries...';

  @override
  String get exportEntriesError => 'Error exporting entries.';

  @override
  String get deleteEntry => 'Delete';

  @override
  String get cancel => 'Cancel';

  @override
  String get done => 'Done';

  @override
  String get tryAgain => 'Try Again';

  @override
  String get recordAgain => 'Record Again';

  @override
  String get saveEntry => 'Save Entry';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get saveReceipt => 'Save Receipt';

  @override
  String get savingLabel => 'Saving...';

  @override
  String get invalidAmountError => 'Please enter a valid amount.';

  @override
  String get deleteEntryDialogTitle => 'Delete entry';

  @override
  String get deleteEntryDialogContent =>
      'Are you sure you want to delete this entry?';

  @override
  String get home_bottom_navigation_label => 'Home';

  @override
  String get reports_bottom_navigation_label => 'Reports';

  @override
  String get about_bottom_navigation_label => 'About';

  @override
  String get settingsNavLabel => 'Settings';

  @override
  String get netBalance => 'Net Balance';

  @override
  String get incomeLabel => 'Income';

  @override
  String get expensesLabel => 'Expenses';

  @override
  String get expenseLabel => 'Expense';

  @override
  String get todayLabel => 'Today';

  @override
  String get yesterdayLabel => 'Yesterday';

  @override
  String get dateLabel => 'Date';

  @override
  String get noEntriesThisMonth => 'No entries this month';

  @override
  String get noEntriesShort => 'No entries';

  @override
  String get noEntriesThisMonthHint =>
      'Tap Voice, Scan, or Add below to track an expense or income in seconds.';

  @override
  String get voiceAction => 'Voice';

  @override
  String get scanAction => 'Scan';

  @override
  String get addAction => 'Add';

  @override
  String get voiceToEntryTitle => 'Voice to Entry';

  @override
  String get voiceHintExample =>
      'Try: \"18.50 lunch at Sweetgreen and 4.50 coffee\"';

  @override
  String get voiceAnalyzing => 'Transcribing & extracting entries...';

  @override
  String get voicePermissionRequired =>
      'Microphone permission is required to record voice entries.';

  @override
  String get voiceParseError =>
      'Could not understand the recording. Please try again.';

  @override
  String get voiceRecordingStartError =>
      'Could not start microphone recording.';

  @override
  String get voiceNoAmountsDetected =>
      'No amounts were detected. Try saying e.g. \"12 dollars for lunch\".';

  @override
  String get reviewVoiceEntrySingle => 'Review Voice Entry';

  @override
  String reviewVoiceEntriesCount(int count) {
    return 'Review $count Voice Entries';
  }

  @override
  String saveAllCount(int count) {
    return 'Save All ($count)';
  }

  @override
  String get noEntriesToSave => 'No entries to save.';

  @override
  String get savedVoiceEntrySingle => 'Saved 1 voice entry.';

  @override
  String savedVoiceEntriesCount(int count) {
    return 'Saved $count voice entries.';
  }

  @override
  String freeAiRemaining(int count) {
    return '$count free left';
  }

  @override
  String get scanReceiptTitle => 'Scan Receipt';

  @override
  String get scanReceiptSubtitle =>
      'Take a clear photo or pick one from your library.';

  @override
  String get galleryLabel => 'Gallery';

  @override
  String get cameraLabel => 'Camera';

  @override
  String get analyzingReceipt => 'Analyzing receipt...';

  @override
  String get receiptAnalyzeFailed =>
      'Could not read receipt clearly. Please try a brighter photo.';

  @override
  String get receiptScanError => 'Failed to scan receipt. Please try again.';

  @override
  String get confirmReceiptTitle => 'Confirm Receipt';

  @override
  String get totalAmountLabel => 'Total Amount';

  @override
  String get merchantLabel => 'Merchant';

  @override
  String lineItemsCount(int count) {
    return 'Line Items ($count)';
  }

  @override
  String get preferencesSection => 'Preferences';

  @override
  String get currencyLabel => 'Currency';

  @override
  String get selectCurrencyTitle => 'Select Currency';

  @override
  String get currencyAutoLabel => 'Auto (Device Locale)';

  @override
  String get appearanceLabel => 'Appearance';

  @override
  String get themeSystem => 'System default';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get accountAndPlusSection => 'Account & Plus';

  @override
  String get plusTitle => 'Super Simple Plus';

  @override
  String get plusActiveSubtitle => 'Active — Unlimited Voice, Receipts & Sync';

  @override
  String get plusInactiveSubtitle =>
      'Unlock unlimited voice, receipts & cloud sync';

  @override
  String get cloudSyncAccountTitle => 'Cloud Sync Account';

  @override
  String get cloudSyncSignedIn => 'Signed in';

  @override
  String get cloudSyncOptionalSubtitle =>
      'Optional — Sign in for multi-device backup';

  @override
  String get signOutLabel => 'Sign out';

  @override
  String get incomeVsExpensesTitle => 'Income vs. Expenses';

  @override
  String get categoryBreakdownTitle => 'Spending by Category';

  @override
  String get noExpensesToBreakDown =>
      'No expense entries yet for category breakdown.';

  @override
  String get day_of_week_monday => 'Mon';

  @override
  String get day_of_week_tuesday => 'Tue';

  @override
  String get day_of_week_wednesday => 'Wed';

  @override
  String get day_of_week_thursday => 'Thu';

  @override
  String get day_of_week_friday => 'Fri';

  @override
  String get day_of_week_saturday => 'Sat';

  @override
  String get day_of_week_sunday => 'Sun';

  @override
  String get reports_bottom_label_january => 'Jan';

  @override
  String get reports_bottom_label_february => 'Feb';

  @override
  String get reports_bottom_label_march => 'Mar';

  @override
  String get reports_bottom_label_april => 'Apr';

  @override
  String get reports_bottom_label_may => 'May';

  @override
  String get reports_bottom_label_june => 'Jun';

  @override
  String get reports_bottom_label_july => 'Jul';

  @override
  String get reports_bottom_label_august => 'Aug';

  @override
  String get reports_bottom_label_september => 'Sep';

  @override
  String get reports_bottom_label_october => 'Oct';

  @override
  String get reports_bottom_label_november => 'Nov';

  @override
  String get reports_bottom_label_december => 'Dec';

  @override
  String get reports_bottom_label_week => 'Week';

  @override
  String get reports_screen_title => 'Reports';

  @override
  String get reports_screen_grouping_daily => 'Daily';

  @override
  String get reports_screen_grouping_weekly => 'Weekly';

  @override
  String get reports_screen_grouping_monthly => 'Monthly';

  @override
  String get about_screen_title => 'About';

  @override
  String get no_entries_found =>
      'No entries found.\nAdd some entries to get started!';

  @override
  String get app_name => 'Super Simple Accountant';

  @override
  String get social_media_title => 'Follow us on Social Media!';

  @override
  String get twitter_title => 'Twitter';

  @override
  String get twitter_handle => '@AccountantApp';

  @override
  String get instagram_title => 'Instagram';

  @override
  String get instagram_handle => '@supersimpleaccountant';

  @override
  String get contact_title => 'Contact';

  @override
  String get contact_subtitle => 'Send us an email';

  @override
  String get attributions_title => 'Attributions';

  @override
  String get attributions_subtitle => 'Icons and illustrations we used';

  @override
  String get copyright_text =>
      '© 2026 Super Simple Accountant\nAll rights reserved.';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingNext => 'Continue';

  @override
  String get onboardingVoiceTitle => 'Just say what you spent.';

  @override
  String get onboardingVoiceSubtitle =>
      'Log one or multiple expenses in seconds—in any language.';

  @override
  String get onboardingReceiptTitle => 'Snap a receipt, done.';

  @override
  String get onboardingReceiptSubtitle =>
      'Instant totals, smart categories, and clear monthly reports.';

  @override
  String get onboardingHeroTitle => 'Just speak.\nYour budget is tracked.';

  @override
  String get onboardingHeroSubtitle =>
      'Say what you spent in plain words — we log every amount, category, and date in seconds.';

  @override
  String get onboardingVoiceSampleQuote =>
      '\"18.50 lunch at Sweetgreen and 4.50 coffee\"';

  @override
  String get onboardingVoiceSampleMeta =>
      'Auto-parsed into 2 entries • Any language';

  @override
  String get voiceSwitchMethodLabel => 'Or switch method';

  @override
  String get captureOptionsTitle => 'Add Entry';

  @override
  String get onboardingFeatureVoiceTitle => 'Voice-to-Entry';

  @override
  String get onboardingFeatureVoiceSubtitle =>
      'Log one or multiple items just by speaking.';

  @override
  String get onboardingFeatureReceiptTitle => 'Receipt Scanner';

  @override
  String get onboardingFeatureReceiptSubtitle =>
      'Snap any receipt for instant, editable totals.';

  @override
  String get onboardingFeatureManualTitle => '2-Second Manual Entry';

  @override
  String get onboardingFeatureManualSubtitle =>
      'Fast, private, offline-first tracking anytime.';

  @override
  String get onboardingCurrencyTitle => 'Pick your currency';

  @override
  String get onboardingCurrencySubtitle =>
      'We auto-detect from your device, or pick one below. You can change this anytime in Settings.';

  @override
  String get onboardingTrialTitle => 'Start tracking in seconds.';

  @override
  String get onboardingTrialSubtitle =>
      'Unlimited manual tracking is always free. No account required.';

  @override
  String get onboardingTrialBullet1 =>
      'Unlimited manual entries & monthly reports';

  @override
  String get onboardingTrialBullet2 =>
      'Voice logging and receipt scanning included';

  @override
  String get onboardingTrialBullet3 =>
      'No account required — your data stays local';

  @override
  String get onboardingStartFree => 'Start Free';

  @override
  String get onboardingExplorePlus => 'Explore Super Simple Plus';

  @override
  String plusFreeQuotaSubtitle(int remaining, int limit) {
    return '$remaining of $limit free voice & receipt entries left';
  }

  @override
  String get manualEntryAction => 'Manual Entry';

  @override
  String savedToMonthMessage(String month) {
    return 'Saved to $month';
  }

  @override
  String get viewAction => 'View';
}
