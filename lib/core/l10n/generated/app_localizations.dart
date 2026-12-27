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

  /// No description provided for @signInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInTitle;

  /// No description provided for @signInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back to FamilyCare'**
  String get signInSubtitle;

  /// No description provided for @signUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get signUpTitle;

  /// No description provided for @signUpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Start sharing care with your family.'**
  String get signUpSubtitle;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get nameLabel;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @signInButton.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInButton;

  /// No description provided for @signUpButton.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get signUpButton;

  /// No description provided for @signUpLink.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get signUpLink;

  /// No description provided for @signInLink.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get signInLink;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @passwordHelper.
  ///
  /// In en, this message translates to:
  /// **'At least 6 characters.'**
  String get passwordHelper;

  /// No description provided for @verificationEmailNotice.
  ///
  /// In en, this message translates to:
  /// **'We will send a verification email after you sign up.'**
  String get verificationEmailNotice;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name.'**
  String get nameRequired;

  /// No description provided for @nameTooLong.
  ///
  /// In en, this message translates to:
  /// **'Name must be 100 characters or fewer.'**
  String get nameTooLong;

  /// No description provided for @emailRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your email.'**
  String get emailRequired;

  /// No description provided for @emailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get emailInvalid;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your password.'**
  String get passwordRequired;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters.'**
  String get passwordTooShort;

  /// No description provided for @authErrorInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'The email address is not valid.'**
  String get authErrorInvalidEmail;

  /// No description provided for @authErrorWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'The password is too weak. Use at least 6 characters.'**
  String get authErrorWeakPassword;

  /// No description provided for @authErrorEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'An account already exists for this email.'**
  String get authErrorEmailInUse;

  /// No description provided for @authErrorWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'Incorrect password. Please try again.'**
  String get authErrorWrongPassword;

  /// No description provided for @authErrorUserNotFound.
  ///
  /// In en, this message translates to:
  /// **'No account found for this email.'**
  String get authErrorUserNotFound;

  /// No description provided for @authErrorInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Incorrect email or password.'**
  String get authErrorInvalidCredentials;

  /// No description provided for @authErrorUserDisabled.
  ///
  /// In en, this message translates to:
  /// **'This account has been disabled.'**
  String get authErrorUserDisabled;

  /// No description provided for @authErrorTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait and try again.'**
  String get authErrorTooManyRequests;

  /// No description provided for @authErrorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get authErrorNetwork;

  /// No description provided for @authErrorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get authErrorUnknown;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter your email and we will send you a link to reset your password.'**
  String get forgotPasswordDescription;

  /// No description provided for @sendResetLink.
  ///
  /// In en, this message translates to:
  /// **'Send reset link'**
  String get sendResetLink;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @resetLinkSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Check your email'**
  String get resetLinkSentTitle;

  /// No description provided for @resetLinkSentMessage.
  ///
  /// In en, this message translates to:
  /// **'If an account exists for this email, a password reset link has been sent.'**
  String get resetLinkSentMessage;

  /// No description provided for @emailVerificationBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your email'**
  String get emailVerificationBannerTitle;

  /// No description provided for @emailVerificationBannerMessage.
  ///
  /// In en, this message translates to:
  /// **'We sent a verification link to your email. You can keep using the app while unverified.'**
  String get emailVerificationBannerMessage;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signOutError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sign out. Please try again.'**
  String get signOutError;

  /// No description provided for @sessionErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your account'**
  String get sessionErrorTitle;

  /// No description provided for @sessionErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get sessionErrorMessage;

  /// No description provided for @recipientSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Care recipient'**
  String get recipientSetupTitle;

  /// No description provided for @recipientSetupHeading.
  ///
  /// In en, this message translates to:
  /// **'Who are you caring for?'**
  String get recipientSetupHeading;

  /// No description provided for @recipientSetupIntro.
  ///
  /// In en, this message translates to:
  /// **'Enter their name and how they are related to you.'**
  String get recipientSetupIntro;

  /// No description provided for @setupStepIndicator.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String setupStepIndicator(int current, int total);

  /// No description provided for @recipientNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Care recipient\'s name'**
  String get recipientNameLabel;

  /// No description provided for @recipientNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the care recipient\'s name.'**
  String get recipientNameRequired;

  /// No description provided for @recipientNameTooLong.
  ///
  /// In en, this message translates to:
  /// **'Name must be 100 characters or fewer.'**
  String get recipientNameTooLong;

  /// No description provided for @relationshipLabel.
  ///
  /// In en, this message translates to:
  /// **'Relationship'**
  String get relationshipLabel;

  /// No description provided for @relationshipRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose a relationship.'**
  String get relationshipRequired;

  /// No description provided for @relationshipDad.
  ///
  /// In en, this message translates to:
  /// **'Dad'**
  String get relationshipDad;

  /// No description provided for @relationshipMom.
  ///
  /// In en, this message translates to:
  /// **'Mom'**
  String get relationshipMom;

  /// No description provided for @relationshipParent.
  ///
  /// In en, this message translates to:
  /// **'Parent'**
  String get relationshipParent;

  /// No description provided for @relationshipPartner.
  ///
  /// In en, this message translates to:
  /// **'Partner'**
  String get relationshipPartner;

  /// No description provided for @relationshipOtherLovedOne.
  ///
  /// In en, this message translates to:
  /// **'Other loved one'**
  String get relationshipOtherLovedOne;

  /// No description provided for @relationshipCustomLabel.
  ///
  /// In en, this message translates to:
  /// **'Relationship'**
  String get relationshipCustomLabel;

  /// No description provided for @relationshipCustomHelper.
  ///
  /// In en, this message translates to:
  /// **'For example: Grandmother, Uncle, Friend'**
  String get relationshipCustomHelper;

  /// No description provided for @relationshipCustomRequired.
  ///
  /// In en, this message translates to:
  /// **'Describe your relationship.'**
  String get relationshipCustomRequired;

  /// No description provided for @relationshipTooLong.
  ///
  /// In en, this message translates to:
  /// **'Relationship must be 40 characters or fewer.'**
  String get relationshipTooLong;

  /// No description provided for @familyOfName.
  ///
  /// In en, this message translates to:
  /// **'Family of {name}'**
  String familyOfName(String name);

  /// No description provided for @saveAndContinue.
  ///
  /// In en, this message translates to:
  /// **'Save and continue'**
  String get saveAndContinue;

  /// No description provided for @careSpaceErrorInvalidInput.
  ///
  /// In en, this message translates to:
  /// **'Check the details and try again.'**
  String get careSpaceErrorInvalidInput;

  /// No description provided for @careSpaceErrorAlreadyHasSpace.
  ///
  /// In en, this message translates to:
  /// **'A care space already exists for this account.'**
  String get careSpaceErrorAlreadyHasSpace;

  /// No description provided for @careSpaceErrorUnauthenticated.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please sign in again.'**
  String get careSpaceErrorUnauthenticated;

  /// No description provided for @careSpaceErrorPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to do this.'**
  String get careSpaceErrorPermissionDenied;

  /// No description provided for @careSpaceErrorUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get careSpaceErrorUnavailable;

  /// No description provided for @careSpaceErrorInvalidData.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get careSpaceErrorInvalidData;

  /// No description provided for @careSpaceErrorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get careSpaceErrorUnknown;

  /// No description provided for @inviteFamilyTitle.
  ///
  /// In en, this message translates to:
  /// **'Invite family'**
  String get inviteFamilyTitle;

  /// No description provided for @skipForNow.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get skipForNow;

  /// No description provided for @dadsViewTitle.
  ///
  /// In en, this message translates to:
  /// **'Dad\'s view'**
  String get dadsViewTitle;

  /// No description provided for @dadsViewPlaceholderMessage.
  ///
  /// In en, this message translates to:
  /// **'Dad\'s view is coming soon.'**
  String get dadsViewPlaceholderMessage;

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String homeGreeting(String name);

  /// No description provided for @homeCareProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Care profile'**
  String get homeCareProfileTitle;

  /// No description provided for @homeRelationship.
  ///
  /// In en, this message translates to:
  /// **'Relationship: {relationship}'**
  String homeRelationship(String relationship);

  /// No description provided for @homeCareProfileLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the care profile. Check your connection and try again.'**
  String get homeCareProfileLoadError;

  /// No description provided for @homeNoCareRecipient.
  ///
  /// In en, this message translates to:
  /// **'No care recipient is set up for this family yet.'**
  String get homeNoCareRecipient;

  /// No description provided for @homeComingSoonMessage.
  ///
  /// In en, this message translates to:
  /// **'Dose, task, and appointment summaries will appear here soon.'**
  String get homeComingSoonMessage;

  /// No description provided for @inviteFamilyHeading.
  ///
  /// In en, this message translates to:
  /// **'Invite your family'**
  String get inviteFamilyHeading;

  /// No description provided for @inviteFamilyIntro.
  ///
  /// In en, this message translates to:
  /// **'Add family members by email. You can invite several people and remove anyone before sending.'**
  String get inviteFamilyIntro;

  /// No description provided for @inviteFamilyLocalNote.
  ///
  /// In en, this message translates to:
  /// **'Local development: invitation links are printed in the Functions emulator log instead of being emailed.'**
  String get inviteFamilyLocalNote;

  /// No description provided for @inviteEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get inviteEmailLabel;

  /// No description provided for @inviteEmailHelper.
  ///
  /// In en, this message translates to:
  /// **'Invitations are sent when you tap Continue.'**
  String get inviteEmailHelper;

  /// No description provided for @inviteAddButton.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get inviteAddButton;

  /// No description provided for @inviteEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter an email address.'**
  String get inviteEmailRequired;

  /// No description provided for @inviteEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get inviteEmailInvalid;

  /// No description provided for @inviteEmailTooLong.
  ///
  /// In en, this message translates to:
  /// **'Email must be 254 characters or fewer.'**
  String get inviteEmailTooLong;

  /// No description provided for @inviteEmailDuplicate.
  ///
  /// In en, this message translates to:
  /// **'This email is already in the list.'**
  String get inviteEmailDuplicate;

  /// No description provided for @inviteFamilyEmptyList.
  ///
  /// In en, this message translates to:
  /// **'No family members added yet.'**
  String get inviteFamilyEmptyList;

  /// No description provided for @inviteRemoveEmailTooltip.
  ///
  /// In en, this message translates to:
  /// **'Remove email'**
  String get inviteRemoveEmailTooltip;

  /// No description provided for @inviteContinueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get inviteContinueButton;

  /// No description provided for @inviteErrorInvalidInput.
  ///
  /// In en, this message translates to:
  /// **'Check the email addresses and try again.'**
  String get inviteErrorInvalidInput;

  /// No description provided for @inviteErrorInvalidInvitation.
  ///
  /// In en, this message translates to:
  /// **'This invitation can\'t be used. It may have expired, been revoked, or already belong to another family.'**
  String get inviteErrorInvalidInvitation;

  /// No description provided for @inviteErrorWrongAccount.
  ///
  /// In en, this message translates to:
  /// **'Sign in with the email address you were invited at and verify it first.'**
  String get inviteErrorWrongAccount;

  /// No description provided for @inviteErrorPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to do this.'**
  String get inviteErrorPermissionDenied;

  /// No description provided for @inviteErrorAlreadyPending.
  ///
  /// In en, this message translates to:
  /// **'An invitation is already pending for this email.'**
  String get inviteErrorAlreadyPending;

  /// No description provided for @inviteErrorUnauthenticated.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please sign in again.'**
  String get inviteErrorUnauthenticated;

  /// No description provided for @inviteErrorUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get inviteErrorUnavailable;

  /// No description provided for @inviteErrorInvalidData.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get inviteErrorInvalidData;

  /// No description provided for @inviteErrorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get inviteErrorUnknown;

  /// No description provided for @familyPendingInvitationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Pending invitations'**
  String get familyPendingInvitationsTitle;

  /// No description provided for @familyNoPendingInvitations.
  ///
  /// In en, this message translates to:
  /// **'No pending invitations.'**
  String get familyNoPendingInvitations;

  /// No description provided for @familyInvitationsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load invitations. Check your connection and try again.'**
  String get familyInvitationsLoadError;

  /// No description provided for @familyRevoke.
  ///
  /// In en, this message translates to:
  /// **'Revoke'**
  String get familyRevoke;

  /// No description provided for @familyRevoking.
  ///
  /// In en, this message translates to:
  /// **'Revoking...'**
  String get familyRevoking;

  /// No description provided for @familyRevokeConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Revoke invitation?'**
  String get familyRevokeConfirmTitle;

  /// No description provided for @familyRevokeConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Revoke the invitation for {email}? They will no longer be able to join.'**
  String familyRevokeConfirmMessage(String email);

  /// No description provided for @familyRevokeConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Revoke'**
  String get familyRevokeConfirmButton;

  /// No description provided for @acceptInvitationTitle.
  ///
  /// In en, this message translates to:
  /// **'Join your family'**
  String get acceptInvitationTitle;

  /// No description provided for @acceptInvitationIntro.
  ///
  /// In en, this message translates to:
  /// **'Paste the invitation link or code you received to join your family\'s care space.'**
  String get acceptInvitationIntro;

  /// No description provided for @acceptInvitationCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Invitation link or code'**
  String get acceptInvitationCodeLabel;

  /// No description provided for @acceptInvitationCodeRequired.
  ///
  /// In en, this message translates to:
  /// **'Paste the invitation link or code.'**
  String get acceptInvitationCodeRequired;

  /// No description provided for @acceptInvitationCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'This link or code doesn\'t look right. Check it and try again.'**
  String get acceptInvitationCodeInvalid;

  /// No description provided for @acceptInvitationButton.
  ///
  /// In en, this message translates to:
  /// **'Accept invitation'**
  String get acceptInvitationButton;

  /// No description provided for @acceptInvitationVerificationRequired.
  ///
  /// In en, this message translates to:
  /// **'Verify your email address before accepting this invitation.'**
  String get acceptInvitationVerificationRequired;

  /// No description provided for @recipientSetupHaveInvitation.
  ///
  /// In en, this message translates to:
  /// **'Have an invitation? Join a family'**
  String get recipientSetupHaveInvitation;

  /// No description provided for @statusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get statusActive;

  /// No description provided for @offlineBannerMessage.
  ///
  /// In en, this message translates to:
  /// **'You are offline. Changes will not be saved.'**
  String get offlineBannerMessage;

  /// No description provided for @medicationsTabAll.
  ///
  /// In en, this message translates to:
  /// **'All medications'**
  String get medicationsTabAll;

  /// No description provided for @medicationsTabToday.
  ///
  /// In en, this message translates to:
  /// **'Today\'s schedule'**
  String get medicationsTabToday;

  /// No description provided for @medicationsTabHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get medicationsTabHistory;

  /// No description provided for @medicationsAddMedication.
  ///
  /// In en, this message translates to:
  /// **'Add medication'**
  String get medicationsAddMedication;

  /// No description provided for @medicationsListEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No medications yet'**
  String get medicationsListEmptyTitle;

  /// No description provided for @medicationsListEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Add a medication to see it here.'**
  String get medicationsListEmptyMessage;

  /// No description provided for @medicationsListLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load medications. Check your connection and try again.'**
  String get medicationsListLoadError;

  /// No description provided for @medicationNoActiveSchedules.
  ///
  /// In en, this message translates to:
  /// **'No active schedule times'**
  String get medicationNoActiveSchedules;

  /// No description provided for @medicationsTodayEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No doses today'**
  String get medicationsTodayEmptyTitle;

  /// No description provided for @medicationsTodayEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'No doses are scheduled for today. You can add a medication to get started.'**
  String get medicationsTodayEmptyMessage;

  /// No description provided for @medicationsHistoryEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No past doses'**
  String get medicationsHistoryEmptyTitle;

  /// No description provided for @medicationsHistoryEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Doses from earlier days will appear here.'**
  String get medicationsHistoryEmptyMessage;

  /// No description provided for @medicationsDosesLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load doses. Check your connection and try again.'**
  String get medicationsDosesLoadError;

  /// No description provided for @medicationsCareProfileLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the care profile. Check your connection and try again.'**
  String get medicationsCareProfileLoadError;

  /// No description provided for @medicationsLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get medicationsLoadMore;

  /// No description provided for @medicationsLoadingMore.
  ///
  /// In en, this message translates to:
  /// **'Loading more...'**
  String get medicationsLoadingMore;

  /// No description provided for @medicationsGroupMorning.
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get medicationsGroupMorning;

  /// No description provided for @medicationsGroupAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Afternoon'**
  String get medicationsGroupAfternoon;

  /// No description provided for @medicationsGroupEvening.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get medicationsGroupEvening;

  /// No description provided for @medicationsGroupNight.
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get medicationsGroupNight;

  /// No description provided for @medicationsConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get medicationsConfirm;

  /// No description provided for @medicationsConfirming.
  ///
  /// In en, this message translates to:
  /// **'Confirming...'**
  String get medicationsConfirming;

  /// No description provided for @medicationsConfirmedBy.
  ///
  /// In en, this message translates to:
  /// **'Confirmed by {name}, {time}'**
  String medicationsConfirmedBy(String name, String time);

  /// No description provided for @medicationsConfirmedByUnknown.
  ///
  /// In en, this message translates to:
  /// **'Confirmed by a family member, {time}'**
  String medicationsConfirmedByUnknown(String time);

  /// No description provided for @medicationsConfirmedByNoTime.
  ///
  /// In en, this message translates to:
  /// **'Confirmed by {name}'**
  String medicationsConfirmedByNoTime(String name);

  /// No description provided for @medicationsConfirmedByUnknownNoTime.
  ///
  /// In en, this message translates to:
  /// **'Confirmed by a family member'**
  String get medicationsConfirmedByUnknownNoTime;

  /// No description provided for @medicationsAssignedCaregivers.
  ///
  /// In en, this message translates to:
  /// **'Assigned caregivers: {names}'**
  String medicationsAssignedCaregivers(String names);

  /// No description provided for @medicationsTimeZoneNote.
  ///
  /// In en, this message translates to:
  /// **'Times shown in {timeZone}'**
  String medicationsTimeZoneNote(String timeZone);

  /// No description provided for @medicationsUnknownMember.
  ///
  /// In en, this message translates to:
  /// **'Family member'**
  String get medicationsUnknownMember;

  /// No description provided for @medicationsViewDetails.
  ///
  /// In en, this message translates to:
  /// **'View details'**
  String get medicationsViewDetails;

  /// No description provided for @medicationsDoseConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Dose confirmed.'**
  String get medicationsDoseConfirmed;

  /// No description provided for @medicationDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Medication details'**
  String get medicationDetailsTitle;

  /// No description provided for @medicationEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit medication'**
  String get medicationEditTitle;

  /// No description provided for @medicationAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add medication'**
  String get medicationAddTitle;

  /// No description provided for @medicationLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this medication. Check your connection and try again.'**
  String get medicationLoadError;

  /// No description provided for @medicationNotFound.
  ///
  /// In en, this message translates to:
  /// **'This medication is no longer available.'**
  String get medicationNotFound;

  /// No description provided for @medicationEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get medicationEdit;

  /// No description provided for @medicationExactNote.
  ///
  /// In en, this message translates to:
  /// **'Enter details exactly as written on the prescription.'**
  String get medicationExactNote;

  /// No description provided for @medicationSectionPrescription.
  ///
  /// In en, this message translates to:
  /// **'Prescription details'**
  String get medicationSectionPrescription;

  /// No description provided for @medicationSectionSchedules.
  ///
  /// In en, this message translates to:
  /// **'Schedules'**
  String get medicationSectionSchedules;

  /// No description provided for @medicationSectionTimes.
  ///
  /// In en, this message translates to:
  /// **'Schedule times'**
  String get medicationSectionTimes;

  /// No description provided for @medicationSectionCaregivers.
  ///
  /// In en, this message translates to:
  /// **'Responsible caregivers'**
  String get medicationSectionCaregivers;

  /// No description provided for @medicationSectionRecentDoses.
  ///
  /// In en, this message translates to:
  /// **'Recent doses'**
  String get medicationSectionRecentDoses;

  /// No description provided for @medicationNoRecentDoses.
  ///
  /// In en, this message translates to:
  /// **'No doses recorded yet.'**
  String get medicationNoRecentDoses;

  /// No description provided for @medicationRecentDosesLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load recent doses.'**
  String get medicationRecentDosesLoadError;

  /// No description provided for @medicationNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Medication name'**
  String get medicationNameLabel;

  /// No description provided for @medicationDosageLabel.
  ///
  /// In en, this message translates to:
  /// **'Prescribed dosage'**
  String get medicationDosageLabel;

  /// No description provided for @medicationInstructionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Instructions (optional)'**
  String get medicationInstructionsLabel;

  /// No description provided for @medicationStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get medicationStatusLabel;

  /// No description provided for @medicationStartsOn.
  ///
  /// In en, this message translates to:
  /// **'Starts {date}'**
  String medicationStartsOn(String date);

  /// No description provided for @medicationEndsOn.
  ///
  /// In en, this message translates to:
  /// **'Ends {date}'**
  String medicationEndsOn(String date);

  /// No description provided for @medicationScheduleActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get medicationScheduleActive;

  /// No description provided for @medicationScheduleInactive.
  ///
  /// In en, this message translates to:
  /// **'No longer active'**
  String get medicationScheduleInactive;

  /// No description provided for @medicationSave.
  ///
  /// In en, this message translates to:
  /// **'Save medication'**
  String get medicationSave;

  /// No description provided for @medicationSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get medicationSaving;

  /// No description provided for @medicationNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the medication name.'**
  String get medicationNameRequired;

  /// No description provided for @medicationNameTooLong.
  ///
  /// In en, this message translates to:
  /// **'Medication name must be 120 characters or fewer.'**
  String get medicationNameTooLong;

  /// No description provided for @medicationDosageRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the prescribed dosage.'**
  String get medicationDosageRequired;

  /// No description provided for @medicationDosageTooLong.
  ///
  /// In en, this message translates to:
  /// **'Prescribed dosage must be 120 characters or fewer.'**
  String get medicationDosageTooLong;

  /// No description provided for @medicationInstructionsTooLong.
  ///
  /// In en, this message translates to:
  /// **'Instructions must be 500 characters or fewer.'**
  String get medicationInstructionsTooLong;

  /// No description provided for @medicationTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get medicationTimeLabel;

  /// No description provided for @medicationChooseTime.
  ///
  /// In en, this message translates to:
  /// **'Choose time'**
  String get medicationChooseTime;

  /// No description provided for @medicationAddTime.
  ///
  /// In en, this message translates to:
  /// **'Add another time'**
  String get medicationAddTime;

  /// No description provided for @medicationRemoveTime.
  ///
  /// In en, this message translates to:
  /// **'Remove time'**
  String get medicationRemoveTime;

  /// No description provided for @medicationTimeRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose a time.'**
  String get medicationTimeRequired;

  /// No description provided for @medicationRecurrenceLabel.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get medicationRecurrenceLabel;

  /// No description provided for @medicationRecurrenceDaily.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get medicationRecurrenceDaily;

  /// No description provided for @medicationRecurrenceWeekdays.
  ///
  /// In en, this message translates to:
  /// **'Selected days'**
  String get medicationRecurrenceWeekdays;

  /// No description provided for @medicationWeekdaysRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one day.'**
  String get medicationWeekdaysRequired;

  /// No description provided for @medicationScheduleRequired.
  ///
  /// In en, this message translates to:
  /// **'Add at least one time.'**
  String get medicationScheduleRequired;

  /// No description provided for @medicationScheduleLimit.
  ///
  /// In en, this message translates to:
  /// **'You can have at most 4 schedules, including old ones.'**
  String get medicationScheduleLimit;

  /// No description provided for @medicationScheduleDuplicate.
  ///
  /// In en, this message translates to:
  /// **'This time is already added.'**
  String get medicationScheduleDuplicate;

  /// No description provided for @medicationCaregiversHelper.
  ///
  /// In en, this message translates to:
  /// **'Choose who is responsible for this medication.'**
  String get medicationCaregiversHelper;

  /// No description provided for @medicationCaregiversRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one caregiver.'**
  String get medicationCaregiversRequired;

  /// No description provided for @medicationCaregiversLimit.
  ///
  /// In en, this message translates to:
  /// **'You can choose up to 5 caregivers.'**
  String get medicationCaregiversLimit;

  /// No description provided for @medicationCaregiversLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load family members. Try again.'**
  String get medicationCaregiversLoadError;

  /// No description provided for @medicationDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get medicationDiscardTitle;

  /// No description provided for @medicationDiscardMessage.
  ///
  /// In en, this message translates to:
  /// **'Your changes haven\'t been saved.'**
  String get medicationDiscardMessage;

  /// No description provided for @medicationDiscardConfirm.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get medicationDiscardConfirm;

  /// No description provided for @medicationKeepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get medicationKeepEditing;

  /// No description provided for @medicationErrorInvalidInput.
  ///
  /// In en, this message translates to:
  /// **'Check the details and try again.'**
  String get medicationErrorInvalidInput;

  /// No description provided for @medicationErrorInvalidData.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get medicationErrorInvalidData;

  /// No description provided for @medicationErrorPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to do this.'**
  String get medicationErrorPermissionDenied;

  /// No description provided for @medicationErrorUnauthenticated.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please sign in again.'**
  String get medicationErrorUnauthenticated;

  /// No description provided for @medicationErrorNotFound.
  ///
  /// In en, this message translates to:
  /// **'This item is no longer available.'**
  String get medicationErrorNotFound;

  /// No description provided for @medicationErrorDoseNotPending.
  ///
  /// In en, this message translates to:
  /// **'This dose can no longer be confirmed. Refresh to see its current status.'**
  String get medicationErrorDoseNotPending;

  /// No description provided for @medicationErrorUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get medicationErrorUnavailable;

  /// No description provided for @medicationErrorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get medicationErrorUnknown;

  /// No description provided for @weekdayMon.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get weekdayMon;

  /// No description provided for @weekdayTue.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get weekdayTue;

  /// No description provided for @weekdayWed.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get weekdayWed;

  /// No description provided for @weekdayThu.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get weekdayThu;

  /// No description provided for @weekdayFri.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get weekdayFri;

  /// No description provided for @weekdaySat.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get weekdaySat;

  /// No description provided for @weekdaySun.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get weekdaySun;

  /// No description provided for @familyMembersTitle.
  ///
  /// In en, this message translates to:
  /// **'Family members'**
  String get familyMembersTitle;

  /// No description provided for @familyMembersLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load family members. Check your connection and try again.'**
  String get familyMembersLoadError;

  /// No description provided for @familyNoMembers.
  ///
  /// In en, this message translates to:
  /// **'No family members to show.'**
  String get familyNoMembers;

  /// No description provided for @familyRoleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Administrator'**
  String get familyRoleAdmin;

  /// No description provided for @familyRoleCaregiver.
  ///
  /// In en, this message translates to:
  /// **'Caregiver'**
  String get familyRoleCaregiver;

  /// No description provided for @familyRoleCareRecipient.
  ///
  /// In en, this message translates to:
  /// **'Care recipient'**
  String get familyRoleCareRecipient;

  /// No description provided for @familyRoleUnknown.
  ///
  /// In en, this message translates to:
  /// **'Family member'**
  String get familyRoleUnknown;

  /// No description provided for @familyTasksTitle.
  ///
  /// In en, this message translates to:
  /// **'Family tasks'**
  String get familyTasksTitle;

  /// No description provided for @familyTasksLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load tasks. Check your connection and try again.'**
  String get familyTasksLoadError;

  /// No description provided for @familyNoTasksTitle.
  ///
  /// In en, this message translates to:
  /// **'No tasks yet'**
  String get familyNoTasksTitle;

  /// No description provided for @familyNoTasksMessage.
  ///
  /// In en, this message translates to:
  /// **'Add a task to share responsibilities with your family.'**
  String get familyNoTasksMessage;

  /// No description provided for @familyAddTask.
  ///
  /// In en, this message translates to:
  /// **'Add task'**
  String get familyAddTask;

  /// No description provided for @familyTaskAdded.
  ///
  /// In en, this message translates to:
  /// **'Task added.'**
  String get familyTaskAdded;

  /// No description provided for @taskTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get taskTitleLabel;

  /// No description provided for @taskTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a task title.'**
  String get taskTitleRequired;

  /// No description provided for @taskTitleTooLong.
  ///
  /// In en, this message translates to:
  /// **'Title must be 120 characters or fewer.'**
  String get taskTitleTooLong;

  /// No description provided for @taskAssigneeLabel.
  ///
  /// In en, this message translates to:
  /// **'Assign to'**
  String get taskAssigneeLabel;

  /// No description provided for @taskAssigneeRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose a family member.'**
  String get taskAssigneeRequired;

  /// No description provided for @taskDueLabel.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get taskDueLabel;

  /// No description provided for @taskDueNone.
  ///
  /// In en, this message translates to:
  /// **'No due date'**
  String get taskDueNone;

  /// No description provided for @taskDueToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get taskDueToday;

  /// No description provided for @taskDueTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get taskDueTomorrow;

  /// No description provided for @taskDueThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get taskDueThisWeek;

  /// No description provided for @taskDuePickDate.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get taskDuePickDate;

  /// No description provided for @taskDueTodayLabel.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get taskDueTodayLabel;

  /// No description provided for @taskDueTomorrowLabel.
  ///
  /// In en, this message translates to:
  /// **'Due tomorrow'**
  String get taskDueTomorrowLabel;

  /// No description provided for @taskDueOn.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String taskDueOn(String date);

  /// No description provided for @taskUnassigned.
  ///
  /// In en, this message translates to:
  /// **'Unassigned'**
  String get taskUnassigned;

  /// No description provided for @taskAssignButton.
  ///
  /// In en, this message translates to:
  /// **'Assign'**
  String get taskAssignButton;

  /// No description provided for @taskAssigning.
  ///
  /// In en, this message translates to:
  /// **'Assigning...'**
  String get taskAssigning;

  /// No description provided for @taskMarkDoneSemantics.
  ///
  /// In en, this message translates to:
  /// **'Mark {title} as done'**
  String taskMarkDoneSemantics(String title);

  /// No description provided for @taskReopenSemantics.
  ///
  /// In en, this message translates to:
  /// **'Reopen {title}'**
  String taskReopenSemantics(String title);

  /// No description provided for @taskErrorInvalidInput.
  ///
  /// In en, this message translates to:
  /// **'Check the details and try again.'**
  String get taskErrorInvalidInput;

  /// No description provided for @taskErrorInvalidData.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get taskErrorInvalidData;

  /// No description provided for @taskErrorPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to do this.'**
  String get taskErrorPermissionDenied;

  /// No description provided for @taskErrorUnauthenticated.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please sign in again.'**
  String get taskErrorUnauthenticated;

  /// No description provided for @taskErrorUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get taskErrorUnavailable;

  /// No description provided for @taskErrorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get taskErrorUnknown;

  /// No description provided for @appointmentErrorInvalidInput.
  ///
  /// In en, this message translates to:
  /// **'Check the details and try again.'**
  String get appointmentErrorInvalidInput;

  /// No description provided for @appointmentErrorInvalidData.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get appointmentErrorInvalidData;

  /// No description provided for @appointmentErrorPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to do this.'**
  String get appointmentErrorPermissionDenied;

  /// No description provided for @appointmentErrorUnauthenticated.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please sign in again.'**
  String get appointmentErrorUnauthenticated;

  /// No description provided for @appointmentErrorNotFound.
  ///
  /// In en, this message translates to:
  /// **'This appointment is no longer available.'**
  String get appointmentErrorNotFound;

  /// No description provided for @appointmentErrorUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get appointmentErrorUnavailable;

  /// No description provided for @appointmentErrorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get appointmentErrorUnknown;

  /// No description provided for @appointmentsTimeZoneNote.
  ///
  /// In en, this message translates to:
  /// **'Times shown in {timeZone}'**
  String appointmentsTimeZoneNote(String timeZone);

  /// No description provided for @appointmentsAddAppointment.
  ///
  /// In en, this message translates to:
  /// **'Add appointment'**
  String get appointmentsAddAppointment;

  /// No description provided for @appointmentsTabUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get appointmentsTabUpcoming;

  /// No description provided for @appointmentsTabPast.
  ///
  /// In en, this message translates to:
  /// **'Past visits'**
  String get appointmentsTabPast;

  /// No description provided for @appointmentsListLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load appointments. Check your connection and try again.'**
  String get appointmentsListLoadError;

  /// No description provided for @appointmentsUpcomingEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No upcoming appointments'**
  String get appointmentsUpcomingEmptyTitle;

  /// No description provided for @appointmentsUpcomingEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Add an appointment so your family can plan together.'**
  String get appointmentsUpcomingEmptyMessage;

  /// No description provided for @appointmentsPastEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No past visits yet'**
  String get appointmentsPastEmptyTitle;

  /// No description provided for @appointmentsPastEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Completed visits and appointments that have passed will appear here.'**
  String get appointmentsPastEmptyMessage;

  /// No description provided for @appointmentDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Appointment details'**
  String get appointmentDetailsTitle;

  /// No description provided for @appointmentLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this appointment. Try again.'**
  String get appointmentLoadError;

  /// No description provided for @appointmentNotFound.
  ///
  /// In en, this message translates to:
  /// **'This appointment is no longer available.'**
  String get appointmentNotFound;

  /// No description provided for @appointmentAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add appointment'**
  String get appointmentAddTitle;

  /// No description provided for @appointmentFormNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Appointment name'**
  String get appointmentFormNameLabel;

  /// No description provided for @appointmentFormDoctorLabel.
  ///
  /// In en, this message translates to:
  /// **'Doctor (optional)'**
  String get appointmentFormDoctorLabel;

  /// No description provided for @appointmentFormLocationLabel.
  ///
  /// In en, this message translates to:
  /// **'Location (optional)'**
  String get appointmentFormLocationLabel;

  /// No description provided for @appointmentFormDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get appointmentFormDateLabel;

  /// No description provided for @appointmentFormTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get appointmentFormTimeLabel;

  /// No description provided for @appointmentFormCaregiversLabel.
  ///
  /// In en, this message translates to:
  /// **'Accompanying caregivers'**
  String get appointmentFormCaregiversLabel;

  /// No description provided for @appointmentFormCaregiversHelper.
  ///
  /// In en, this message translates to:
  /// **'Choose who will accompany the care recipient.'**
  String get appointmentFormCaregiversHelper;

  /// No description provided for @appointmentFormNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get appointmentFormNotesLabel;

  /// No description provided for @appointmentFormPickDate.
  ///
  /// In en, this message translates to:
  /// **'Choose date'**
  String get appointmentFormPickDate;

  /// No description provided for @appointmentFormPickTime.
  ///
  /// In en, this message translates to:
  /// **'Choose time'**
  String get appointmentFormPickTime;

  /// No description provided for @appointmentFormSave.
  ///
  /// In en, this message translates to:
  /// **'Save appointment'**
  String get appointmentFormSave;

  /// No description provided for @appointmentFormSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get appointmentFormSaving;

  /// No description provided for @appointmentNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter an appointment name.'**
  String get appointmentNameRequired;

  /// No description provided for @appointmentNameTooLong.
  ///
  /// In en, this message translates to:
  /// **'Appointment name must be 120 characters or fewer.'**
  String get appointmentNameTooLong;

  /// No description provided for @appointmentDoctorTooLong.
  ///
  /// In en, this message translates to:
  /// **'Doctor\'s name must be 120 characters or fewer.'**
  String get appointmentDoctorTooLong;

  /// No description provided for @appointmentLocationTooLong.
  ///
  /// In en, this message translates to:
  /// **'Location must be 200 characters or fewer.'**
  String get appointmentLocationTooLong;

  /// No description provided for @appointmentNotesTooLong.
  ///
  /// In en, this message translates to:
  /// **'Notes must be 1000 characters or fewer.'**
  String get appointmentNotesTooLong;

  /// No description provided for @appointmentDateRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose a date.'**
  String get appointmentDateRequired;

  /// No description provided for @appointmentTimeRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose a time.'**
  String get appointmentTimeRequired;

  /// No description provided for @appointmentCaregiversRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one accompanying caregiver.'**
  String get appointmentCaregiversRequired;

  /// No description provided for @appointmentCaregiversLimit.
  ///
  /// In en, this message translates to:
  /// **'You can choose up to 5 caregivers.'**
  String get appointmentCaregiversLimit;

  /// No description provided for @appointmentCaregiversLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load family members. Try again.'**
  String get appointmentCaregiversLoadError;

  /// No description provided for @appointmentAdded.
  ///
  /// In en, this message translates to:
  /// **'Appointment added.'**
  String get appointmentAdded;

  /// No description provided for @appointmentDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get appointmentDiscardTitle;

  /// No description provided for @appointmentDiscardMessage.
  ///
  /// In en, this message translates to:
  /// **'Your changes haven\'t been saved.'**
  String get appointmentDiscardMessage;

  /// No description provided for @appointmentDiscardConfirm.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get appointmentDiscardConfirm;

  /// No description provided for @appointmentKeepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get appointmentKeepEditing;

  /// No description provided for @appointmentMarkDone.
  ///
  /// In en, this message translates to:
  /// **'Mark appointment done'**
  String get appointmentMarkDone;

  /// No description provided for @appointmentMarkingDone.
  ///
  /// In en, this message translates to:
  /// **'Marking done...'**
  String get appointmentMarkingDone;

  /// No description provided for @appointmentDoneSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Appointment marked done.'**
  String get appointmentDoneSnackbar;

  /// No description provided for @appointmentCompletedBy.
  ///
  /// In en, this message translates to:
  /// **'Marked done by {name} on {dateTime}'**
  String appointmentCompletedBy(String name, String dateTime);

  /// No description provided for @appointmentUnknownMember.
  ///
  /// In en, this message translates to:
  /// **'Family member'**
  String get appointmentUnknownMember;

  /// No description provided for @appointmentNamesSeparator.
  ///
  /// In en, this message translates to:
  /// **', '**
  String get appointmentNamesSeparator;

  /// No description provided for @appointmentDoctorLine.
  ///
  /// In en, this message translates to:
  /// **'Doctor: {name}'**
  String appointmentDoctorLine(String name);

  /// No description provided for @appointmentLocationLine.
  ///
  /// In en, this message translates to:
  /// **'Location: {location}'**
  String appointmentLocationLine(String location);

  /// No description provided for @appointmentAccompanyingLine.
  ///
  /// In en, this message translates to:
  /// **'Accompanying: {names}'**
  String appointmentAccompanyingLine(String names);

  /// No description provided for @appointmentDateTime.
  ///
  /// In en, this message translates to:
  /// **'{date} at {time}'**
  String appointmentDateTime(String date, String time);

  /// No description provided for @appointmentDateTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Date and time'**
  String get appointmentDateTimeLabel;

  /// No description provided for @appointmentTimeZoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Time zone'**
  String get appointmentTimeZoneLabel;

  /// No description provided for @appointmentDoctorLabel.
  ///
  /// In en, this message translates to:
  /// **'Doctor'**
  String get appointmentDoctorLabel;

  /// No description provided for @appointmentLocationLabel.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get appointmentLocationLabel;

  /// No description provided for @appointmentNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get appointmentNotesLabel;

  /// No description provided for @appointmentAccompanyingLabel.
  ///
  /// In en, this message translates to:
  /// **'Accompanying caregivers'**
  String get appointmentAccompanyingLabel;

  /// No description provided for @healthRecordsPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Private records'**
  String get healthRecordsPrivacyTitle;

  /// No description provided for @healthRecordsPrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'Only administrators and caregivers in your family can see these records.'**
  String get healthRecordsPrivacyNote;

  /// No description provided for @healthRecordsCategoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get healthRecordsCategoriesTitle;

  /// No description provided for @healthRecordsCategoryPrescription.
  ///
  /// In en, this message translates to:
  /// **'Prescriptions'**
  String get healthRecordsCategoryPrescription;

  /// No description provided for @healthRecordsCategoryDoctorNote.
  ///
  /// In en, this message translates to:
  /// **'Doctor\'s notes'**
  String get healthRecordsCategoryDoctorNote;

  /// No description provided for @healthRecordsCategoryMedicalHistory.
  ///
  /// In en, this message translates to:
  /// **'Medical history'**
  String get healthRecordsCategoryMedicalHistory;

  /// No description provided for @healthRecordsCategoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get healthRecordsCategoryOther;

  /// No description provided for @healthRecordsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No health records yet'**
  String get healthRecordsEmptyTitle;

  /// No description provided for @healthRecordsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Documents added to completed appointments will appear here.'**
  String get healthRecordsEmptyMessage;

  /// No description provided for @healthRecordsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load health records. Check your connection and try again.'**
  String get healthRecordsLoadError;

  /// No description provided for @healthRecordsOpenAppointment.
  ///
  /// In en, this message translates to:
  /// **'Open appointment details for {title}'**
  String healthRecordsOpenAppointment(String title);

  /// No description provided for @healthDocumentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Related documents'**
  String get healthDocumentsTitle;

  /// No description provided for @healthDocumentsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add document'**
  String get healthDocumentsAdd;

  /// No description provided for @healthDocumentsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No documents yet. Add a prescription, doctor\'s note, or other document.'**
  String get healthDocumentsEmpty;

  /// No description provided for @healthDocumentsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load documents. Check your connection and try again.'**
  String get healthDocumentsLoadError;

  /// No description provided for @healthDocumentUploadTitle.
  ///
  /// In en, this message translates to:
  /// **'Upload document'**
  String get healthDocumentUploadTitle;

  /// No description provided for @healthDocumentTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get healthDocumentTitleLabel;

  /// No description provided for @healthDocumentTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a title.'**
  String get healthDocumentTitleRequired;

  /// No description provided for @healthDocumentTitleTooLong.
  ///
  /// In en, this message translates to:
  /// **'Title must be 255 characters or fewer.'**
  String get healthDocumentTitleTooLong;

  /// No description provided for @healthDocumentCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get healthDocumentCategoryLabel;

  /// No description provided for @healthDocumentSelectedFile.
  ///
  /// In en, this message translates to:
  /// **'Selected file'**
  String get healthDocumentSelectedFile;

  /// No description provided for @healthDocumentUploadHelper.
  ///
  /// In en, this message translates to:
  /// **'PDF, JPEG, or PNG, up to 10 MB.'**
  String get healthDocumentUploadHelper;

  /// No description provided for @healthDocumentUploadButton.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get healthDocumentUploadButton;

  /// No description provided for @healthDocumentUploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading...'**
  String get healthDocumentUploading;

  /// No description provided for @healthDocumentUploaded.
  ///
  /// In en, this message translates to:
  /// **'Document uploaded.'**
  String get healthDocumentUploaded;

  /// No description provided for @healthDocumentViewTooltip.
  ///
  /// In en, this message translates to:
  /// **'View {name}'**
  String healthDocumentViewTooltip(String name);

  /// No description provided for @healthDocumentDownloadTooltip.
  ///
  /// In en, this message translates to:
  /// **'Download {name}'**
  String healthDocumentDownloadTooltip(String name);

  /// No description provided for @healthDocumentRemoveTooltip.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String healthDocumentRemoveTooltip(String name);

  /// No description provided for @healthDocumentDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Document saved.'**
  String get healthDocumentDownloaded;

  /// No description provided for @healthDocumentRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove document?'**
  String get healthDocumentRemoveTitle;

  /// No description provided for @healthDocumentRemoveMessage.
  ///
  /// In en, this message translates to:
  /// **'Remove \"{title}\"? This deletes the document for everyone in your family.'**
  String healthDocumentRemoveMessage(String title);

  /// No description provided for @healthDocumentRemoveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get healthDocumentRemoveConfirm;

  /// No description provided for @healthDocumentRemoved.
  ///
  /// In en, this message translates to:
  /// **'Document removed.'**
  String get healthDocumentRemoved;

  /// No description provided for @healthDocumentPreviewSemantics.
  ///
  /// In en, this message translates to:
  /// **'Preview of {name}'**
  String healthDocumentPreviewSemantics(String name);

  /// No description provided for @healthDocumentNoPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview is not available for this document.'**
  String get healthDocumentNoPreview;

  /// No description provided for @healthRecordErrorInvalidInput.
  ///
  /// In en, this message translates to:
  /// **'Check the details and try again.'**
  String get healthRecordErrorInvalidInput;

  /// No description provided for @healthRecordErrorInvalidFile.
  ///
  /// In en, this message translates to:
  /// **'This file can\'t be used. Choose a PDF, JPEG, or PNG file up to 10 MB.'**
  String get healthRecordErrorInvalidFile;

  /// No description provided for @healthRecordErrorInvalidData.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get healthRecordErrorInvalidData;

  /// No description provided for @healthRecordErrorPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to do this.'**
  String get healthRecordErrorPermissionDenied;

  /// No description provided for @healthRecordErrorUnauthenticated.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please sign in again.'**
  String get healthRecordErrorUnauthenticated;

  /// No description provided for @healthRecordErrorNotFound.
  ///
  /// In en, this message translates to:
  /// **'This document is no longer available.'**
  String get healthRecordErrorNotFound;

  /// No description provided for @healthRecordErrorUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get healthRecordErrorUnavailable;

  /// No description provided for @healthRecordErrorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get healthRecordErrorUnknown;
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
