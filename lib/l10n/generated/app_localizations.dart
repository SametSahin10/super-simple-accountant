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
  /// **'© 2024 Super Simple Accountant\nAll rights reserved.'**
  String get copyright_text;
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
