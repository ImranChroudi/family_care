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
