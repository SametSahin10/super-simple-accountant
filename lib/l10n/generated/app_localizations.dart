import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('tr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Super Simple Accountant'**
  String get appTitle;

  /// No description provided for @addEntry.
  ///
  /// In en, this message translates to:
  /// **'Add Entry'**
  String get addEntry;

  /// No description provided for @editEntry.
  ///
  /// In en, this message translates to:
  /// **'Edit Entry'**
  String get editEntry;

  /// No description provided for @seeMore.
  ///
  /// In en, this message translates to:
  /// **'See more'**
  String get seeMore;

  /// No description provided for @noDescription.
  ///
  /// In en, this message translates to:
  /// **'No description'**
  String get noDescription;

  /// No description provided for @amountTextFieldHint.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amountTextFieldHint;

  /// No description provided for @descriptionTextFieldHint.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get descriptionTextFieldHint;

  /// No description provided for @allEntries.
  ///
  /// In en, this message translates to:
  /// **'All Entries'**
  String get allEntries;

  /// No description provided for @categoryDropdownHint.
  ///
  /// In en, this message translates to:
  /// **'Category (optional)'**
  String get categoryDropdownHint;

  /// No description provided for @categoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get categoryLabel;

  /// No description provided for @categoryFoodAndDrinks.
  ///
  /// In en, this message translates to:
  /// **'Food & Drinks'**
  String get categoryFoodAndDrinks;

  /// No description provided for @categoryShopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get categoryShopping;

  /// No description provided for @categoryTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get categoryTransport;

  /// No description provided for @categoryHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get categoryHome;

  /// No description provided for @categoryEntertainment.
  ///
  /// In en, this message translates to:
  /// **'Entertainment'**
  String get categoryEntertainment;

  /// No description provided for @categoryHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get categoryHealth;

  /// No description provided for @categoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get categoryOther;

  /// No description provided for @exportEntries.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get exportEntries;

  /// No description provided for @exportFormatTitle.
  ///
  /// In en, this message translates to:
  /// **'Export Entries'**
  String get exportFormatTitle;

  /// No description provided for @exportPdfTitle.
  ///
  /// In en, this message translates to:
  /// **'Export as PDF'**
  String get exportPdfTitle;

  /// No description provided for @exportPdfSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Formatted summary & transaction table'**
  String get exportPdfSubtitle;

  /// No description provided for @exportCsvTitle.
  ///
  /// In en, this message translates to:
  /// **'Export as CSV'**
  String get exportCsvTitle;

  /// No description provided for @exportCsvSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Spreadsheet-ready file for Excel or Numbers'**
  String get exportCsvSubtitle;

  /// No description provided for @exportingEntries.
  ///
  /// In en, this message translates to:
  /// **'Exporting entries...'**
  String get exportingEntries;

  /// No description provided for @exportEntriesError.
  ///
  /// In en, this message translates to:
  /// **'Error exporting entries.'**
  String get exportEntriesError;

  /// No description provided for @deleteEntry.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteEntry;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// No description provided for @recordAgain.
  ///
  /// In en, this message translates to:
  /// **'Record Again'**
  String get recordAgain;

  /// No description provided for @saveEntry.
  ///
  /// In en, this message translates to:
  /// **'Save Entry'**
  String get saveEntry;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @saveReceipt.
  ///
  /// In en, this message translates to:
  /// **'Save Receipt'**
  String get saveReceipt;

  /// No description provided for @savingLabel.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get savingLabel;

  /// No description provided for @invalidAmountError.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid amount.'**
  String get invalidAmountError;

  /// No description provided for @deleteEntryDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete entry'**
  String get deleteEntryDialogTitle;

  /// No description provided for @deleteEntryDialogContent.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this entry?'**
  String get deleteEntryDialogContent;

  /// No description provided for @home_bottom_navigation_label.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home_bottom_navigation_label;

  /// No description provided for @reports_bottom_navigation_label.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get reports_bottom_navigation_label;

  /// No description provided for @about_bottom_navigation_label.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about_bottom_navigation_label;

  /// No description provided for @settingsNavLabel.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsNavLabel;

  /// No description provided for @netBalance.
  ///
  /// In en, this message translates to:
  /// **'Net Balance'**
  String get netBalance;

  /// No description provided for @incomeLabel.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get incomeLabel;

  /// No description provided for @expensesLabel.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get expensesLabel;

  /// No description provided for @expenseLabel.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get expenseLabel;

  /// No description provided for @todayLabel.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get todayLabel;

  /// No description provided for @yesterdayLabel.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterdayLabel;

  /// No description provided for @dateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get dateLabel;

  /// No description provided for @noEntriesThisMonth.
  ///
  /// In en, this message translates to:
  /// **'No entries this month'**
  String get noEntriesThisMonth;

  /// No description provided for @noEntriesShort.
  ///
  /// In en, this message translates to:
  /// **'No entries'**
  String get noEntriesShort;

  /// No description provided for @noEntriesThisMonthHint.
  ///
  /// In en, this message translates to:
  /// **'Tap Voice, Scan, or Add below to track an expense or income in seconds.'**
  String get noEntriesThisMonthHint;

  /// No description provided for @voiceAction.
  ///
  /// In en, this message translates to:
  /// **'Voice'**
  String get voiceAction;

  /// No description provided for @scanAction.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get scanAction;

  /// No description provided for @addAction.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addAction;

  /// No description provided for @voiceToEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Voice to Entry'**
  String get voiceToEntryTitle;

  /// No description provided for @voiceHintExample.
  ///
  /// In en, this message translates to:
  /// **'Try: \"18.50 lunch at Sweetgreen and 4.50 coffee\"'**
  String get voiceHintExample;

  /// No description provided for @voiceAnalyzing.
  ///
  /// In en, this message translates to:
  /// **'Transcribing & extracting entries...'**
  String get voiceAnalyzing;

  /// No description provided for @voicePermissionRequired.
  ///
  /// In en, this message translates to:
  /// **'Microphone permission is required to record voice entries.'**
  String get voicePermissionRequired;

  /// No description provided for @voiceParseError.
  ///
  /// In en, this message translates to:
  /// **'Could not understand the recording. Please try again.'**
  String get voiceParseError;

  /// No description provided for @voiceRecordingStartError.
  ///
  /// In en, this message translates to:
  /// **'Could not start microphone recording.'**
  String get voiceRecordingStartError;

  /// No description provided for @voiceNoAmountsDetected.
  ///
  /// In en, this message translates to:
  /// **'No amounts were detected. Try saying e.g. \"12 dollars for lunch\".'**
  String get voiceNoAmountsDetected;

  /// No description provided for @reviewVoiceEntrySingle.
  ///
  /// In en, this message translates to:
  /// **'Review Voice Entry'**
  String get reviewVoiceEntrySingle;

  /// No description provided for @reviewVoiceEntriesCount.
  ///
  /// In en, this message translates to:
  /// **'Review {count} Voice Entries'**
  String reviewVoiceEntriesCount(int count);

  /// No description provided for @saveAllCount.
  ///
  /// In en, this message translates to:
  /// **'Save All ({count})'**
  String saveAllCount(int count);

  /// No description provided for @noEntriesToSave.
  ///
  /// In en, this message translates to:
  /// **'No entries to save.'**
  String get noEntriesToSave;

  /// No description provided for @savedVoiceEntrySingle.
  ///
  /// In en, this message translates to:
  /// **'Saved 1 voice entry.'**
  String get savedVoiceEntrySingle;

  /// No description provided for @savedVoiceEntriesCount.
  ///
  /// In en, this message translates to:
  /// **'Saved {count} voice entries.'**
  String savedVoiceEntriesCount(int count);

  /// No description provided for @freeAiRemaining.
  ///
  /// In en, this message translates to:
  /// **'{count} free left'**
  String freeAiRemaining(int count);

  /// No description provided for @scanReceiptTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan Receipt'**
  String get scanReceiptTitle;

  /// No description provided for @scanReceiptSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Take a clear photo or pick one from your library.'**
  String get scanReceiptSubtitle;

  /// No description provided for @galleryLabel.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get galleryLabel;

  /// No description provided for @cameraLabel.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get cameraLabel;

  /// No description provided for @analyzingReceipt.
  ///
  /// In en, this message translates to:
  /// **'Analyzing receipt...'**
  String get analyzingReceipt;

  /// No description provided for @receiptAnalyzeFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not read receipt clearly. Please try a brighter photo.'**
  String get receiptAnalyzeFailed;

  /// No description provided for @receiptScanError.
  ///
  /// In en, this message translates to:
  /// **'Failed to scan receipt. Please try again.'**
  String get receiptScanError;

  /// No description provided for @confirmReceiptTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm Receipt'**
  String get confirmReceiptTitle;

  /// No description provided for @totalAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Amount'**
  String get totalAmountLabel;

  /// No description provided for @merchantLabel.
  ///
  /// In en, this message translates to:
  /// **'Merchant'**
  String get merchantLabel;

  /// No description provided for @lineItemsCount.
  ///
  /// In en, this message translates to:
  /// **'Line Items ({count})'**
  String lineItemsCount(int count);

  /// No description provided for @preferencesSection.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get preferencesSection;

  /// No description provided for @currencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get currencyLabel;

  /// No description provided for @selectCurrencyTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Currency'**
  String get selectCurrencyTitle;

  /// No description provided for @currencyAutoLabel.
  ///
  /// In en, this message translates to:
  /// **'Auto (Device Locale)'**
  String get currencyAutoLabel;

  /// No description provided for @appearanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceLabel;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @accountAndPlusSection.
  ///
  /// In en, this message translates to:
  /// **'Account & Plus'**
  String get accountAndPlusSection;

  /// No description provided for @plusTitle.
  ///
  /// In en, this message translates to:
  /// **'Super Simple Plus'**
  String get plusTitle;

  /// No description provided for @plusActiveSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Active — Unlimited Voice, Receipts & Sync'**
  String get plusActiveSubtitle;

  /// No description provided for @plusInactiveSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock unlimited voice, receipts & cloud sync'**
  String get plusInactiveSubtitle;

  /// No description provided for @cloudSyncAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Cloud Sync Account'**
  String get cloudSyncAccountTitle;

  /// No description provided for @cloudSyncSignedIn.
  ///
  /// In en, this message translates to:
  /// **'Signed in'**
  String get cloudSyncSignedIn;

  /// No description provided for @cloudSyncOptionalSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Optional — Sign in for multi-device backup'**
  String get cloudSyncOptionalSubtitle;

  /// No description provided for @signOutLabel.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOutLabel;

  /// No description provided for @incomeVsExpensesTitle.
  ///
  /// In en, this message translates to:
  /// **'Income vs. Expenses'**
  String get incomeVsExpensesTitle;

  /// No description provided for @categoryBreakdownTitle.
  ///
  /// In en, this message translates to:
  /// **'Spending by Category'**
  String get categoryBreakdownTitle;

  /// No description provided for @noExpensesToBreakDown.
  ///
  /// In en, this message translates to:
  /// **'No expense entries yet for category breakdown.'**
  String get noExpensesToBreakDown;

  /// No description provided for @day_of_week_monday.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get day_of_week_monday;

  /// No description provided for @day_of_week_tuesday.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get day_of_week_tuesday;

  /// No description provided for @day_of_week_wednesday.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get day_of_week_wednesday;

  /// No description provided for @day_of_week_thursday.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get day_of_week_thursday;

  /// No description provided for @day_of_week_friday.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get day_of_week_friday;

  /// No description provided for @day_of_week_saturday.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get day_of_week_saturday;

  /// No description provided for @day_of_week_sunday.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get day_of_week_sunday;

  /// No description provided for @reports_bottom_label_january.
  ///
  /// In en, this message translates to:
  /// **'Jan'**
  String get reports_bottom_label_january;

  /// No description provided for @reports_bottom_label_february.
  ///
  /// In en, this message translates to:
  /// **'Feb'**
  String get reports_bottom_label_february;

  /// No description provided for @reports_bottom_label_march.
  ///
  /// In en, this message translates to:
  /// **'Mar'**
  String get reports_bottom_label_march;

  /// No description provided for @reports_bottom_label_april.
  ///
  /// In en, this message translates to:
  /// **'Apr'**
  String get reports_bottom_label_april;

  /// No description provided for @reports_bottom_label_may.
  ///
  /// In en, this message translates to:
  /// **'May'**
  String get reports_bottom_label_may;

  /// No description provided for @reports_bottom_label_june.
  ///
  /// In en, this message translates to:
  /// **'Jun'**
  String get reports_bottom_label_june;

  /// No description provided for @reports_bottom_label_july.
  ///
  /// In en, this message translates to:
  /// **'Jul'**
  String get reports_bottom_label_july;

  /// No description provided for @reports_bottom_label_august.
  ///
  /// In en, this message translates to:
  /// **'Aug'**
  String get reports_bottom_label_august;

  /// No description provided for @reports_bottom_label_september.
  ///
  /// In en, this message translates to:
  /// **'Sep'**
  String get reports_bottom_label_september;

  /// No description provided for @reports_bottom_label_october.
  ///
  /// In en, this message translates to:
  /// **'Oct'**
  String get reports_bottom_label_october;

  /// No description provided for @reports_bottom_label_november.
  ///
  /// In en, this message translates to:
  /// **'Nov'**
  String get reports_bottom_label_november;

  /// No description provided for @reports_bottom_label_december.
  ///
  /// In en, this message translates to:
  /// **'Dec'**
  String get reports_bottom_label_december;

  /// No description provided for @reports_bottom_label_week.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get reports_bottom_label_week;

  /// No description provided for @reports_screen_title.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get reports_screen_title;

  /// No description provided for @reports_screen_grouping_daily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get reports_screen_grouping_daily;

  /// No description provided for @reports_screen_grouping_weekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get reports_screen_grouping_weekly;

  /// No description provided for @reports_screen_grouping_monthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get reports_screen_grouping_monthly;

  /// No description provided for @about_screen_title.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about_screen_title;

  /// No description provided for @no_entries_found.
  ///
  /// In en, this message translates to:
  /// **'No entries found.\nAdd some entries to get started!'**
  String get no_entries_found;

  /// No description provided for @app_name.
  ///
  /// In en, this message translates to:
  /// **'Super Simple Accountant'**
  String get app_name;

  /// No description provided for @social_media_title.
  ///
  /// In en, this message translates to:
  /// **'Follow us on Social Media!'**
  String get social_media_title;

  /// No description provided for @twitter_title.
  ///
  /// In en, this message translates to:
  /// **'Twitter'**
  String get twitter_title;

  /// No description provided for @twitter_handle.
  ///
  /// In en, this message translates to:
  /// **'@AccountantApp'**
  String get twitter_handle;

  /// No description provided for @instagram_title.
  ///
  /// In en, this message translates to:
  /// **'Instagram'**
  String get instagram_title;

  /// No description provided for @instagram_handle.
  ///
  /// In en, this message translates to:
  /// **'@supersimpleaccountant'**
  String get instagram_handle;

  /// No description provided for @contact_title.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get contact_title;

  /// No description provided for @contact_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Send us an email'**
  String get contact_subtitle;

  /// No description provided for @attributions_title.
  ///
  /// In en, this message translates to:
  /// **'Attributions'**
  String get attributions_title;

  /// No description provided for @attributions_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Icons and illustrations we used'**
  String get attributions_subtitle;

  /// No description provided for @copyright_text.
  ///
  /// In en, this message translates to:
  /// **'© 2026 Super Simple Accountant\nAll rights reserved.'**
  String get copyright_text;

  /// No description provided for @onboardingSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// No description provided for @onboardingNext.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get onboardingNext;

  /// No description provided for @onboardingVoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Just say what you spent.'**
  String get onboardingVoiceTitle;

  /// No description provided for @onboardingVoiceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Log one or multiple expenses in seconds—in any language.'**
  String get onboardingVoiceSubtitle;

  /// No description provided for @onboardingReceiptTitle.
  ///
  /// In en, this message translates to:
  /// **'Snap a receipt, done.'**
  String get onboardingReceiptTitle;

  /// No description provided for @onboardingReceiptSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Instant totals, smart categories, and clear monthly reports.'**
  String get onboardingReceiptSubtitle;

  /// No description provided for @onboardingHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Just speak.\nYour budget is tracked.'**
  String get onboardingHeroTitle;

  /// No description provided for @onboardingHeroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Say what you spent in plain words — we log every amount, category, and date in seconds.'**
  String get onboardingHeroSubtitle;

  /// No description provided for @onboardingVoiceSampleQuote.
  ///
  /// In en, this message translates to:
  /// **'\"18.50 lunch at Sweetgreen and 4.50 coffee\"'**
  String get onboardingVoiceSampleQuote;

  /// No description provided for @onboardingVoiceSampleMeta.
  ///
  /// In en, this message translates to:
  /// **'Auto-parsed into 2 entries • Any language'**
  String get onboardingVoiceSampleMeta;

  /// No description provided for @voiceSwitchMethodLabel.
  ///
  /// In en, this message translates to:
  /// **'Or switch method'**
  String get voiceSwitchMethodLabel;

  /// No description provided for @captureOptionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Entry'**
  String get captureOptionsTitle;

  /// No description provided for @onboardingFeatureVoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Voice-to-Entry'**
  String get onboardingFeatureVoiceTitle;

  /// No description provided for @onboardingFeatureVoiceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Log one or multiple items just by speaking.'**
  String get onboardingFeatureVoiceSubtitle;

  /// No description provided for @onboardingFeatureReceiptTitle.
  ///
  /// In en, this message translates to:
  /// **'Receipt Scanner'**
  String get onboardingFeatureReceiptTitle;

  /// No description provided for @onboardingFeatureReceiptSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Snap any receipt for instant, editable totals.'**
  String get onboardingFeatureReceiptSubtitle;

  /// No description provided for @onboardingFeatureManualTitle.
  ///
  /// In en, this message translates to:
  /// **'2-Second Manual Entry'**
  String get onboardingFeatureManualTitle;

  /// No description provided for @onboardingFeatureManualSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Fast, private, offline-first tracking anytime.'**
  String get onboardingFeatureManualSubtitle;

  /// No description provided for @onboardingCurrencyTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick your currency'**
  String get onboardingCurrencyTitle;

  /// No description provided for @onboardingCurrencySubtitle.
  ///
  /// In en, this message translates to:
  /// **'We auto-detect from your device, or pick one below. You can change this anytime in Settings.'**
  String get onboardingCurrencySubtitle;

  /// No description provided for @onboardingTrialTitle.
  ///
  /// In en, this message translates to:
  /// **'Start tracking in seconds.'**
  String get onboardingTrialTitle;

  /// No description provided for @onboardingTrialSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Unlimited manual tracking is always free. No account required.'**
  String get onboardingTrialSubtitle;

  /// No description provided for @onboardingTrialBullet1.
  ///
  /// In en, this message translates to:
  /// **'Unlimited manual entries & monthly reports'**
  String get onboardingTrialBullet1;

  /// No description provided for @onboardingTrialBullet2.
  ///
  /// In en, this message translates to:
  /// **'Voice logging and receipt scanning included'**
  String get onboardingTrialBullet2;

  /// No description provided for @onboardingTrialBullet3.
  ///
  /// In en, this message translates to:
  /// **'No account required — your data stays local'**
  String get onboardingTrialBullet3;

  /// No description provided for @onboardingStartFree.
  ///
  /// In en, this message translates to:
  /// **'Start Free'**
  String get onboardingStartFree;

  /// No description provided for @onboardingExplorePlus.
  ///
  /// In en, this message translates to:
  /// **'Explore Super Simple Plus'**
  String get onboardingExplorePlus;

  /// No description provided for @plusFreeQuotaSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{remaining} of {limit} free voice & receipt entries left'**
  String plusFreeQuotaSubtitle(int remaining, int limit);

  /// No description provided for @manualEntryAction.
  ///
  /// In en, this message translates to:
  /// **'Manual Entry'**
  String get manualEntryAction;

  /// No description provided for @savedToMonthMessage.
  ///
  /// In en, this message translates to:
  /// **'Saved to {month}'**
  String savedToMonthMessage(String month);

  /// No description provided for @viewAction.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get viewAction;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
