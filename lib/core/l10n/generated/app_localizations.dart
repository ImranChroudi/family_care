import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// Application name
  ///
  /// In en, this message translates to:
  /// **'FamilyCare'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navMedications.
  ///
  /// In en, this message translates to:
  /// **'Medications'**
  String get navMedications;

  /// No description provided for @navFamily.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get navFamily;

  /// No description provided for @navAppointments.
  ///
  /// In en, this message translates to:
  /// **'Appointments'**
  String get navAppointments;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @navHealthRecords.
  ///
  /// In en, this message translates to:
  /// **'Health records'**
  String get navHealthRecords;

  /// No description provided for @placeholderMessage.
  ///
  /// In en, this message translates to:
  /// **'This section is coming soon.'**
  String get placeholderMessage;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// No description provided for @errorTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorTitle;

  /// No description provided for @errorMessage.
  ///
  /// In en, this message translates to:
  /// **'Please try again.'**
  String get errorMessage;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @statusTaken.
  ///
  /// In en, this message translates to:
  /// **'Taken'**
  String get statusTaken;

  /// No description provided for @statusDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get statusDone;

  /// No description provided for @statusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// No description provided for @statusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get statusPending;

  /// No description provided for @statusScheduled.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get statusScheduled;

  /// No description provided for @statusOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get statusOpen;

  /// No description provided for @statusNeedsAttention.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get statusNeedsAttention;

  /// No description provided for @statusNotConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Not confirmed'**
  String get statusNotConfirmed;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @statusPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get statusPaused;

  /// No description provided for @statusEnded.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get statusEnded;

  /// No description provided for @startupNotConfiguredTitle.
  ///
  /// In en, this message translates to:
  /// **'Firebase is not configured'**
  String get startupNotConfiguredTitle;

  /// No description provided for @startupNotConfiguredMessage.
  ///
  /// In en, this message translates to:
  /// **'Start the local Firebase emulators and run the app with USE_FIREBASE_EMULATORS=true.'**
  String get startupNotConfiguredMessage;

  /// No description provided for @startupInitFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Firebase failed to initialize'**
  String get startupInitFailedTitle;

  /// No description provided for @startupInitFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Check that the Firebase emulators are running, then try again.'**
  String get startupInitFailedMessage;

  /// No description provided for @emulatorCheckEntry.
  ///
  /// In en, this message translates to:
  /// **'Emulator check (debug)'**
  String get emulatorCheckEntry;

  /// No description provided for @emulatorCheckTitle.
  ///
  /// In en, this message translates to:
  /// **'Emulator check (temporary)'**
  String get emulatorCheckTitle;

  /// No description provided for @emulatorCheckWarning.
  ///
  /// In en, this message translates to:
  /// **'Temporary debug check. Not available in release builds.'**
  String get emulatorCheckWarning;

  /// No description provided for @emulatorCheckDescription.
  ///
  /// In en, this message translates to:
  /// **'Verify anonymous sign-in, Firestore, Cloud Functions, and Storage against the local emulators.'**
  String get emulatorCheckDescription;

  /// No description provided for @emulatorCheckRun.
  ///
  /// In en, this message translates to:
  /// **'Run check'**
  String get emulatorCheckRun;

  /// No description provided for @emulatorCheckAuth.
  ///
  /// In en, this message translates to:
  /// **'Anonymous sign-in'**
  String get emulatorCheckAuth;

  /// No description provided for @emulatorCheckFirestore.
  ///
  /// In en, this message translates to:
  /// **'Firestore write and read'**
  String get emulatorCheckFirestore;

  /// No description provided for @emulatorCheckFunctions.
  ///
  /// In en, this message translates to:
  /// **'Cloud Functions ping'**
  String get emulatorCheckFunctions;

  /// No description provided for @emulatorCheckStorage.
  ///
  /// In en, this message translates to:
  /// **'Storage upload'**
  String get emulatorCheckStorage;

  /// No description provided for @emulatorCheckPassed.
  ///
  /// In en, this message translates to:
  /// **'Passed'**
  String get emulatorCheckPassed;

  /// No description provided for @emulatorCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get emulatorCheckFailed;

  /// No description provided for @emulatorCheckRunning.
  ///
  /// In en, this message translates to:
  /// **'Running...'**
  String get emulatorCheckRunning;

  /// No description provided for @emulatorCheckNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Not started'**
  String get emulatorCheckNotStarted;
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
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
