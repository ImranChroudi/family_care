// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'FamilyCare';

  @override
  String get navHome => 'Home';

  @override
  String get navMedications => 'Medications';

  @override
  String get navFamily => 'Family';

  @override
  String get navAppointments => 'Appointments';

  @override
  String get navProfile => 'Profile';

  @override
  String get navHealthRecords => 'Health records';

  @override
  String get placeholderMessage => 'This section is coming soon.';

  @override
  String get loading => 'Loading';

  @override
  String get errorTitle => 'Something went wrong';

  @override
  String get errorMessage => 'Please try again.';

  @override
  String get retry => 'Retry';

  @override
  String get statusTaken => 'Taken';

  @override
  String get statusDone => 'Done';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusPending => 'Pending';

  @override
  String get statusScheduled => 'Scheduled';

  @override
  String get statusOpen => 'Open';

  @override
  String get statusNeedsAttention => 'Needs attention';

  @override
  String get statusNotConfirmed => 'Not confirmed';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get statusPaused => 'Paused';

  @override
  String get statusEnded => 'Ended';

  @override
  String get startupNotConfiguredTitle => 'Firebase is not configured';

  @override
  String get startupNotConfiguredMessage =>
      'Start the local Firebase emulators and run the app with USE_FIREBASE_EMULATORS=true.';

  @override
  String get startupInitFailedTitle => 'Firebase failed to initialize';

  @override
  String get startupInitFailedMessage =>
      'Check that the Firebase emulators are running, then try again.';

  @override
  String get emulatorCheckEntry => 'Emulator check (debug)';

  @override
  String get emulatorCheckTitle => 'Emulator check (temporary)';

  @override
  String get emulatorCheckWarning =>
      'Temporary debug check. Not available in release builds.';

  @override
  String get emulatorCheckDescription =>
      'Verify anonymous sign-in, Firestore, Cloud Functions, and Storage against the local emulators.';

  @override
  String get emulatorCheckRun => 'Run check';

  @override
  String get emulatorCheckAuth => 'Anonymous sign-in';

  @override
  String get emulatorCheckFirestore => 'Firestore write and read';

  @override
  String get emulatorCheckFunctions => 'Cloud Functions ping';

  @override
  String get emulatorCheckStorage => 'Storage upload';

  @override
  String get emulatorCheckPassed => 'Passed';

  @override
  String get emulatorCheckFailed => 'Failed';

  @override
  String get emulatorCheckRunning => 'Running...';

  @override
  String get emulatorCheckNotStarted => 'Not started';

  @override
  String get signInTitle => 'Sign in';

  @override
  String get signInSubtitle => 'Welcome back to FamilyCare';

  @override
  String get signUpTitle => 'Create account';

  @override
  String get signUpSubtitle => 'Start sharing care with your family.';

  @override
  String get nameLabel => 'Full name';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get signInButton => 'Sign in';

  @override
  String get signUpButton => 'Create account';

  @override
  String get signUpLink => 'Create an account';

  @override
  String get signInLink => 'Back to sign in';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get passwordHelper => 'At least 6 characters.';

  @override
  String get verificationEmailNotice =>
      'We will send a verification email after you sign up.';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get nameRequired => 'Enter your full name.';

  @override
  String get nameTooLong => 'Name must be 100 characters or fewer.';

  @override
  String get emailRequired => 'Enter your email.';

  @override
  String get emailInvalid => 'Enter a valid email address.';

  @override
  String get passwordRequired => 'Enter your password.';

  @override
  String get passwordTooShort => 'Password must be at least 6 characters.';

  @override
  String get authErrorInvalidEmail => 'The email address is not valid.';

  @override
  String get authErrorWeakPassword =>
      'The password is too weak. Use at least 6 characters.';

  @override
  String get authErrorEmailInUse => 'An account already exists for this email.';

  @override
  String get authErrorWrongPassword => 'Incorrect password. Please try again.';

  @override
  String get authErrorUserNotFound => 'No account found for this email.';

  @override
  String get authErrorInvalidCredentials => 'Incorrect email or password.';

  @override
  String get authErrorUserDisabled => 'This account has been disabled.';

  @override
  String get authErrorTooManyRequests =>
      'Too many attempts. Please wait and try again.';

  @override
  String get authErrorNetwork => 'Check your connection and try again.';

  @override
  String get authErrorUnknown => 'Something went wrong. Please try again.';

  @override
  String get forgotPasswordTitle => 'Reset password';

  @override
  String get forgotPasswordDescription =>
      'Enter your email and we will send you a link to reset your password.';

  @override
  String get sendResetLink => 'Send reset link';

  @override
  String get cancel => 'Cancel';

  @override
  String get close => 'Close';

  @override
  String get resetLinkSentTitle => 'Check your email';

  @override
  String get resetLinkSentMessage =>
      'If an account exists for this email, a password reset link has been sent.';

  @override
  String get emailVerificationBannerTitle => 'Verify your email';

  @override
  String get emailVerificationBannerMessage =>
      'We sent a verification link to your email. You can keep using the app while unverified.';

  @override
  String get signOut => 'Sign out';

  @override
  String get signOutError => 'Couldn\'t sign out. Please try again.';

  @override
  String get sessionErrorTitle => 'Couldn\'t load your account';

  @override
  String get sessionErrorMessage => 'Check your connection and try again.';

  @override
  String get recipientSetupTitle => 'Care recipient';

  @override
  String get recipientSetupHeading => 'Who are you caring for?';

  @override
  String get recipientSetupIntro =>
      'Enter their name and how they are related to you.';

  @override
  String setupStepIndicator(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get recipientNameLabel => 'Care recipient\'s name';

  @override
  String get recipientNameRequired => 'Enter the care recipient\'s name.';

  @override
  String get recipientNameTooLong => 'Name must be 100 characters or fewer.';

  @override
  String get relationshipLabel => 'Relationship';

  @override
  String get relationshipRequired => 'Choose a relationship.';

  @override
  String get relationshipDad => 'Dad';

  @override
  String get relationshipMom => 'Mom';

  @override
  String get relationshipParent => 'Parent';

  @override
  String get relationshipPartner => 'Partner';

  @override
  String get relationshipOtherLovedOne => 'Other loved one';

  @override
  String get relationshipCustomLabel => 'Relationship';

  @override
  String get relationshipCustomHelper =>
      'For example: Grandmother, Uncle, Friend';

  @override
  String get relationshipCustomRequired => 'Describe your relationship.';

  @override
  String get relationshipTooLong =>
      'Relationship must be 40 characters or fewer.';

  @override
  String familyOfName(String name) {
    return 'Family of $name';
  }

  @override
  String get saveAndContinue => 'Save and continue';

  @override
  String get careSpaceErrorInvalidInput => 'Check the details and try again.';

  @override
  String get careSpaceErrorAlreadyHasSpace =>
      'A care space already exists for this account.';

  @override
  String get careSpaceErrorUnauthenticated =>
      'Your session has expired. Please sign in again.';

  @override
  String get careSpaceErrorPermissionDenied =>
      'You don\'t have permission to do this.';

  @override
  String get careSpaceErrorUnavailable =>
      'Check your connection and try again.';

  @override
  String get careSpaceErrorInvalidData =>
      'Something went wrong. Please try again.';

  @override
  String get careSpaceErrorUnknown => 'Something went wrong. Please try again.';

  @override
  String get inviteFamilyTitle => 'Invite family';

  @override
  String get skipForNow => 'Skip for now';

  @override
  String get dadsViewTitle => 'Dad\'s view';

  @override
  String get dadsViewPlaceholderMessage => 'Dad\'s view is coming soon.';

  @override
  String homeGreeting(String name) {
    return 'Hello, $name';
  }

  @override
  String get homeCareProfileTitle => 'Care profile';

  @override
  String homeRelationship(String relationship) {
    return 'Relationship: $relationship';
  }

  @override
  String get homeCareProfileLoadError =>
      'Couldn\'t load the care profile. Check your connection and try again.';

  @override
  String get homeNoCareRecipient =>
      'No care recipient is set up for this family yet.';

  @override
  String get homeComingSoonMessage =>
      'Dose, task, and appointment summaries will appear here soon.';

  @override
  String get inviteFamilyHeading => 'Invite your family';

  @override
  String get inviteFamilyIntro =>
      'Add family members by email. You can invite several people and remove anyone before sending.';

  @override
  String get inviteFamilyLocalNote =>
      'Local development: invitation links are printed in the Functions emulator log instead of being emailed.';

  @override
  String get inviteEmailLabel => 'Email address';

  @override
  String get inviteEmailHelper => 'Invitations are sent when you tap Continue.';

  @override
  String get inviteAddButton => 'Add';

  @override
  String get inviteEmailRequired => 'Enter an email address.';

  @override
  String get inviteEmailInvalid => 'Enter a valid email address.';

  @override
  String get inviteEmailTooLong => 'Email must be 254 characters or fewer.';

  @override
  String get inviteEmailDuplicate => 'This email is already in the list.';

  @override
  String get inviteFamilyEmptyList => 'No family members added yet.';

  @override
  String get inviteRemoveEmailTooltip => 'Remove email';

  @override
  String get inviteContinueButton => 'Continue';

  @override
  String get inviteErrorInvalidInput =>
      'Check the email addresses and try again.';

  @override
  String get inviteErrorInvalidInvitation =>
      'This invitation can\'t be used. It may have expired, been revoked, or already belong to another family.';

  @override
  String get inviteErrorWrongAccount =>
      'Sign in with the email address you were invited at and verify it first.';

  @override
  String get inviteErrorPermissionDenied =>
      'You don\'t have permission to do this.';

  @override
  String get inviteErrorAlreadyPending =>
      'An invitation is already pending for this email.';

  @override
  String get inviteErrorUnauthenticated =>
      'Your session has expired. Please sign in again.';

  @override
  String get inviteErrorUnavailable => 'Check your connection and try again.';

  @override
  String get inviteErrorInvalidData =>
      'Something went wrong. Please try again.';

  @override
  String get inviteErrorUnknown => 'Something went wrong. Please try again.';

  @override
  String get familyPendingInvitationsTitle => 'Pending invitations';

  @override
  String get familyNoPendingInvitations => 'No pending invitations.';

  @override
  String get familyInvitationsLoadError =>
      'Couldn\'t load invitations. Check your connection and try again.';

  @override
  String get familyRevoke => 'Revoke';

  @override
  String get familyRevoking => 'Revoking...';

  @override
  String get familyRevokeConfirmTitle => 'Revoke invitation?';

  @override
  String familyRevokeConfirmMessage(String email) {
    return 'Revoke the invitation for $email? They will no longer be able to join.';
  }

  @override
  String get familyRevokeConfirmButton => 'Revoke';

  @override
  String get acceptInvitationTitle => 'Join your family';

  @override
  String get acceptInvitationIntro =>
      'Paste the invitation link or code you received to join your family\'s care space.';

  @override
  String get acceptInvitationCodeLabel => 'Invitation link or code';

  @override
  String get acceptInvitationCodeRequired =>
      'Paste the invitation link or code.';

  @override
  String get acceptInvitationCodeInvalid =>
      'This link or code doesn\'t look right. Check it and try again.';

  @override
  String get acceptInvitationButton => 'Accept invitation';

  @override
  String get acceptInvitationVerificationRequired =>
      'Verify your email address before accepting this invitation.';

  @override
  String get recipientSetupHaveInvitation =>
      'Have an invitation? Join a family';

  @override
  String get statusActive => 'Active';

  @override
  String get offlineBannerMessage =>
      'You are offline. Changes will not be saved.';

  @override
  String get medicationsTabAll => 'All medications';

  @override
  String get medicationsTabToday => 'Today\'s schedule';

  @override
  String get medicationsTabHistory => 'History';

  @override
  String get medicationsAddMedication => 'Add medication';

  @override
  String get medicationsListEmptyTitle => 'No medications yet';

  @override
  String get medicationsListEmptyMessage => 'Add a medication to see it here.';

  @override
  String get medicationsListLoadError =>
      'Couldn\'t load medications. Check your connection and try again.';

  @override
  String get medicationNoActiveSchedules => 'No active schedule times';

  @override
  String get medicationsTodayEmptyTitle => 'No doses today';

  @override
  String get medicationsTodayEmptyMessage =>
      'No doses are scheduled for today. You can add a medication to get started.';

  @override
  String get medicationsHistoryEmptyTitle => 'No past doses';

  @override
  String get medicationsHistoryEmptyMessage =>
      'Doses from earlier days will appear here.';

  @override
  String get medicationsDosesLoadError =>
      'Couldn\'t load doses. Check your connection and try again.';

  @override
  String get medicationsCareProfileLoadError =>
      'Couldn\'t load the care profile. Check your connection and try again.';

  @override
  String get medicationsLoadMore => 'Load more';

  @override
  String get medicationsLoadingMore => 'Loading more...';

  @override
  String get medicationsGroupMorning => 'Morning';

  @override
  String get medicationsGroupAfternoon => 'Afternoon';

  @override
  String get medicationsGroupEvening => 'Evening';

  @override
  String get medicationsGroupNight => 'Night';

  @override
  String get medicationsConfirm => 'Confirm';

  @override
  String get medicationsConfirming => 'Confirming...';

  @override
  String medicationsConfirmedBy(String name, String time) {
    return 'Confirmed by $name, $time';
  }

  @override
  String medicationsConfirmedByUnknown(String time) {
    return 'Confirmed by a family member, $time';
  }

  @override
  String medicationsConfirmedByNoTime(String name) {
    return 'Confirmed by $name';
  }

  @override
  String get medicationsConfirmedByUnknownNoTime =>
      'Confirmed by a family member';

  @override
  String medicationsAssignedCaregivers(String names) {
    return 'Assigned caregivers: $names';
  }

  @override
  String medicationsTimeZoneNote(String timeZone) {
    return 'Times shown in $timeZone';
  }

  @override
  String get medicationsUnknownMember => 'Family member';

  @override
  String get medicationsViewDetails => 'View details';

  @override
  String get medicationsDoseConfirmed => 'Dose confirmed.';

  @override
  String get medicationDetailsTitle => 'Medication details';

  @override
  String get medicationEditTitle => 'Edit medication';

  @override
  String get medicationAddTitle => 'Add medication';

  @override
  String get medicationLoadError =>
      'Couldn\'t load this medication. Check your connection and try again.';

  @override
  String get medicationNotFound => 'This medication is no longer available.';

  @override
  String get medicationEdit => 'Edit';

  @override
  String get medicationExactNote =>
      'Enter details exactly as written on the prescription.';

  @override
  String get medicationSectionPrescription => 'Prescription details';

  @override
  String get medicationSectionSchedules => 'Schedules';

  @override
  String get medicationSectionTimes => 'Schedule times';

  @override
  String get medicationSectionCaregivers => 'Responsible caregivers';

  @override
  String get medicationSectionRecentDoses => 'Recent doses';

  @override
  String get medicationNoRecentDoses => 'No doses recorded yet.';

  @override
  String get medicationRecentDosesLoadError => 'Couldn\'t load recent doses.';

  @override
  String get medicationNameLabel => 'Medication name';

  @override
  String get medicationDosageLabel => 'Prescribed dosage';

  @override
  String get medicationInstructionsLabel => 'Instructions (optional)';

  @override
  String get medicationStatusLabel => 'Status';

  @override
  String medicationStartsOn(String date) {
    return 'Starts $date';
  }

  @override
  String medicationEndsOn(String date) {
    return 'Ends $date';
  }

  @override
  String get medicationScheduleActive => 'Active';

  @override
  String get medicationScheduleInactive => 'No longer active';

  @override
  String get medicationSave => 'Save medication';

  @override
  String get medicationSaving => 'Saving...';

  @override
  String get medicationNameRequired => 'Enter the medication name.';

  @override
  String get medicationNameTooLong =>
      'Medication name must be 120 characters or fewer.';

  @override
  String get medicationDosageRequired => 'Enter the prescribed dosage.';

  @override
  String get medicationDosageTooLong =>
      'Prescribed dosage must be 120 characters or fewer.';

  @override
  String get medicationInstructionsTooLong =>
      'Instructions must be 500 characters or fewer.';

  @override
  String get medicationTimeLabel => 'Time';

  @override
  String get medicationChooseTime => 'Choose time';

  @override
  String get medicationAddTime => 'Add another time';

  @override
  String get medicationRemoveTime => 'Remove time';

  @override
  String get medicationTimeRequired => 'Choose a time.';

  @override
  String get medicationRecurrenceLabel => 'Repeat';

  @override
  String get medicationRecurrenceDaily => 'Every day';

  @override
  String get medicationRecurrenceWeekdays => 'Selected days';

  @override
  String get medicationWeekdaysRequired => 'Choose at least one day.';

  @override
  String get medicationScheduleRequired => 'Add at least one time.';

  @override
  String get medicationScheduleLimit =>
      'You can have at most 4 schedules, including old ones.';

  @override
  String get medicationScheduleDuplicate => 'This time is already added.';

  @override
  String get medicationCaregiversHelper =>
      'Choose who is responsible for this medication.';

  @override
  String get medicationCaregiversRequired => 'Choose at least one caregiver.';

  @override
  String get medicationCaregiversLimit => 'You can choose up to 5 caregivers.';

  @override
  String get medicationCaregiversLoadError =>
      'Couldn\'t load family members. Try again.';

  @override
  String get medicationDiscardTitle => 'Discard changes?';

  @override
  String get medicationDiscardMessage => 'Your changes haven\'t been saved.';

  @override
  String get medicationDiscardConfirm => 'Discard';

  @override
  String get medicationKeepEditing => 'Keep editing';

  @override
  String get medicationErrorInvalidInput => 'Check the details and try again.';

  @override
  String get medicationErrorInvalidData =>
      'Something went wrong. Please try again.';

  @override
  String get medicationErrorPermissionDenied =>
      'You don\'t have permission to do this.';

  @override
  String get medicationErrorUnauthenticated =>
      'Your session has expired. Please sign in again.';

  @override
  String get medicationErrorNotFound => 'This item is no longer available.';

  @override
  String get medicationErrorDoseNotPending =>
      'This dose can no longer be confirmed. Refresh to see its current status.';

  @override
  String get medicationErrorUnavailable =>
      'Check your connection and try again.';

  @override
  String get medicationErrorUnknown =>
      'Something went wrong. Please try again.';

  @override
  String get weekdayMon => 'Mon';

  @override
  String get weekdayTue => 'Tue';

  @override
  String get weekdayWed => 'Wed';

  @override
  String get weekdayThu => 'Thu';

  @override
  String get weekdayFri => 'Fri';

  @override
  String get weekdaySat => 'Sat';

  @override
  String get weekdaySun => 'Sun';

  @override
  String get familyMembersTitle => 'Family members';

  @override
  String get familyMembersLoadError =>
      'Couldn\'t load family members. Check your connection and try again.';

  @override
  String get familyNoMembers => 'No family members to show.';

  @override
  String get familyRoleAdmin => 'Administrator';

  @override
  String get familyRoleCaregiver => 'Caregiver';

  @override
  String get familyRoleCareRecipient => 'Care recipient';

  @override
  String get familyRoleUnknown => 'Family member';

  @override
  String get familyTasksTitle => 'Family tasks';

  @override
  String get familyTasksLoadError =>
      'Couldn\'t load tasks. Check your connection and try again.';

  @override
  String get familyNoTasksTitle => 'No tasks yet';

  @override
  String get familyNoTasksMessage =>
      'Add a task to share responsibilities with your family.';

  @override
  String get familyAddTask => 'Add task';

  @override
  String get familyTaskAdded => 'Task added.';

  @override
  String get taskTitleLabel => 'Title';

  @override
  String get taskTitleRequired => 'Enter a task title.';

  @override
  String get taskTitleTooLong => 'Title must be 120 characters or fewer.';

  @override
  String get taskAssigneeLabel => 'Assign to';

  @override
  String get taskAssigneeRequired => 'Choose a family member.';

  @override
  String get taskDueLabel => 'Due';

  @override
  String get taskDueNone => 'No due date';

  @override
  String get taskDueToday => 'Today';

  @override
  String get taskDueTomorrow => 'Tomorrow';

  @override
  String get taskDueThisWeek => 'This week';

  @override
  String get taskDuePickDate => 'Pick a date';

  @override
  String get taskDueTodayLabel => 'Due today';

  @override
  String get taskDueTomorrowLabel => 'Due tomorrow';

  @override
  String taskDueOn(String date) {
    return 'Due $date';
  }

  @override
  String get taskUnassigned => 'Unassigned';

  @override
  String get taskAssignButton => 'Assign';

  @override
  String get taskAssigning => 'Assigning...';

  @override
  String taskMarkDoneSemantics(String title) {
    return 'Mark $title as done';
  }

  @override
  String taskReopenSemantics(String title) {
    return 'Reopen $title';
  }

  @override
  String get taskErrorInvalidInput => 'Check the details and try again.';

  @override
  String get taskErrorInvalidData => 'Something went wrong. Please try again.';

  @override
  String get taskErrorPermissionDenied =>
      'You don\'t have permission to do this.';

  @override
  String get taskErrorUnauthenticated =>
      'Your session has expired. Please sign in again.';

  @override
  String get taskErrorUnavailable => 'Check your connection and try again.';

  @override
  String get taskErrorUnknown => 'Something went wrong. Please try again.';

  @override
  String get appointmentErrorInvalidInput => 'Check the details and try again.';

  @override
  String get appointmentErrorInvalidData =>
      'Something went wrong. Please try again.';

  @override
  String get appointmentErrorPermissionDenied =>
      'You don\'t have permission to do this.';

  @override
  String get appointmentErrorUnauthenticated =>
      'Your session has expired. Please sign in again.';

  @override
  String get appointmentErrorNotFound =>
      'This appointment is no longer available.';

  @override
  String get appointmentErrorUnavailable =>
      'Check your connection and try again.';

  @override
  String get appointmentErrorUnknown =>
      'Something went wrong. Please try again.';

  @override
  String appointmentsTimeZoneNote(String timeZone) {
    return 'Times shown in $timeZone';
  }

  @override
  String get appointmentsAddAppointment => 'Add appointment';

  @override
  String get appointmentsTabUpcoming => 'Upcoming';

  @override
  String get appointmentsTabPast => 'Past visits';

  @override
  String get appointmentsListLoadError =>
      'Couldn\'t load appointments. Check your connection and try again.';

  @override
  String get appointmentsUpcomingEmptyTitle => 'No upcoming appointments';

  @override
  String get appointmentsUpcomingEmptyMessage =>
      'Add an appointment so your family can plan together.';

  @override
  String get appointmentsPastEmptyTitle => 'No past visits yet';

  @override
  String get appointmentsPastEmptyMessage =>
      'Completed visits and appointments that have passed will appear here.';

  @override
  String get appointmentDetailsTitle => 'Appointment details';

  @override
  String get appointmentLoadError =>
      'Couldn\'t load this appointment. Try again.';

  @override
  String get appointmentNotFound => 'This appointment is no longer available.';

  @override
  String get appointmentAddTitle => 'Add appointment';

  @override
  String get appointmentFormNameLabel => 'Appointment name';

  @override
  String get appointmentFormDoctorLabel => 'Doctor (optional)';

  @override
  String get appointmentFormLocationLabel => 'Location (optional)';

  @override
  String get appointmentFormDateLabel => 'Date';

  @override
  String get appointmentFormTimeLabel => 'Time';

  @override
  String get appointmentFormCaregiversLabel => 'Accompanying caregivers';

  @override
  String get appointmentFormCaregiversHelper =>
      'Choose who will accompany the care recipient.';

  @override
  String get appointmentFormNotesLabel => 'Notes (optional)';

  @override
  String get appointmentFormPickDate => 'Choose date';

  @override
  String get appointmentFormPickTime => 'Choose time';

  @override
  String get appointmentFormSave => 'Save appointment';

  @override
  String get appointmentFormSaving => 'Saving...';

  @override
  String get appointmentNameRequired => 'Enter an appointment name.';

  @override
  String get appointmentNameTooLong =>
      'Appointment name must be 120 characters or fewer.';

  @override
  String get appointmentDoctorTooLong =>
      'Doctor\'s name must be 120 characters or fewer.';

  @override
  String get appointmentLocationTooLong =>
      'Location must be 200 characters or fewer.';

  @override
  String get appointmentNotesTooLong =>
      'Notes must be 1000 characters or fewer.';

  @override
  String get appointmentDateRequired => 'Choose a date.';

  @override
  String get appointmentTimeRequired => 'Choose a time.';

  @override
  String get appointmentCaregiversRequired =>
      'Choose at least one accompanying caregiver.';

  @override
  String get appointmentCaregiversLimit => 'You can choose up to 5 caregivers.';

  @override
  String get appointmentCaregiversLoadError =>
      'Couldn\'t load family members. Try again.';

  @override
  String get appointmentAdded => 'Appointment added.';

  @override
  String get appointmentDiscardTitle => 'Discard changes?';

  @override
  String get appointmentDiscardMessage => 'Your changes haven\'t been saved.';

  @override
  String get appointmentDiscardConfirm => 'Discard';

  @override
  String get appointmentKeepEditing => 'Keep editing';

  @override
  String get appointmentMarkDone => 'Mark appointment done';

  @override
  String get appointmentMarkingDone => 'Marking done...';

  @override
  String get appointmentDoneSnackbar => 'Appointment marked done.';

  @override
  String appointmentCompletedBy(String name, String dateTime) {
    return 'Marked done by $name on $dateTime';
  }

  @override
  String get appointmentUnknownMember => 'Family member';

  @override
  String get appointmentNamesSeparator => ', ';

  @override
  String appointmentDoctorLine(String name) {
    return 'Doctor: $name';
  }

  @override
  String appointmentLocationLine(String location) {
    return 'Location: $location';
  }

  @override
  String appointmentAccompanyingLine(String names) {
    return 'Accompanying: $names';
  }

  @override
  String appointmentDateTime(String date, String time) {
    return '$date at $time';
  }

  @override
  String get appointmentDateTimeLabel => 'Date and time';

  @override
  String get appointmentTimeZoneLabel => 'Time zone';

  @override
  String get appointmentDoctorLabel => 'Doctor';

  @override
  String get appointmentLocationLabel => 'Location';

  @override
  String get appointmentNotesLabel => 'Notes';

  @override
  String get appointmentAccompanyingLabel => 'Accompanying caregivers';

  @override
  String get healthRecordsPrivacyTitle => 'Private records';

  @override
  String get healthRecordsPrivacyNote =>
      'Only administrators and caregivers in your family can see these records.';

  @override
  String get healthRecordsCategoriesTitle => 'Categories';

  @override
  String get healthRecordsCategoryPrescription => 'Prescriptions';

  @override
  String get healthRecordsCategoryDoctorNote => 'Doctor\'s notes';

  @override
  String get healthRecordsCategoryMedicalHistory => 'Medical history';

  @override
  String get healthRecordsCategoryOther => 'Other';

  @override
  String get healthRecordsEmptyTitle => 'No health records yet';

  @override
  String get healthRecordsEmptyMessage =>
      'Documents added to completed appointments will appear here.';

  @override
  String get healthRecordsLoadError =>
      'Couldn\'t load health records. Check your connection and try again.';

  @override
  String healthRecordsOpenAppointment(String title) {
    return 'Open appointment details for $title';
  }

  @override
  String get healthDocumentsTitle => 'Related documents';

  @override
  String get healthDocumentsAdd => 'Add document';

  @override
  String get healthDocumentsEmpty =>
      'No documents yet. Add a prescription, doctor\'s note, or other document.';

  @override
  String get healthDocumentsLoadError =>
      'Couldn\'t load documents. Check your connection and try again.';

  @override
  String get healthDocumentUploadTitle => 'Upload document';

  @override
  String get healthDocumentTitleLabel => 'Title';

  @override
  String get healthDocumentTitleRequired => 'Enter a title.';

  @override
  String get healthDocumentTitleTooLong =>
      'Title must be 255 characters or fewer.';

  @override
  String get healthDocumentCategoryLabel => 'Category';

  @override
  String get healthDocumentSelectedFile => 'Selected file';

  @override
  String get healthDocumentUploadHelper => 'PDF, JPEG, or PNG, up to 10 MB.';

  @override
  String get healthDocumentUploadButton => 'Upload';

  @override
  String get healthDocumentUploading => 'Uploading...';

  @override
  String get healthDocumentUploaded => 'Document uploaded.';

  @override
  String healthDocumentViewTooltip(String name) {
    return 'View $name';
  }

  @override
  String healthDocumentDownloadTooltip(String name) {
    return 'Download $name';
  }

  @override
  String healthDocumentRemoveTooltip(String name) {
    return 'Remove $name';
  }

  @override
  String get healthDocumentDownloaded => 'Document saved.';

  @override
  String get healthDocumentRemoveTitle => 'Remove document?';

  @override
  String healthDocumentRemoveMessage(String title) {
    return 'Remove \"$title\"? This deletes the document for everyone in your family.';
  }

  @override
  String get healthDocumentRemoveConfirm => 'Remove';

  @override
  String get healthDocumentRemoved => 'Document removed.';

  @override
  String healthDocumentPreviewSemantics(String name) {
    return 'Preview of $name';
  }

  @override
  String get healthDocumentNoPreview =>
      'Preview is not available for this document.';

  @override
  String get healthRecordErrorInvalidInput =>
      'Check the details and try again.';

  @override
  String get healthRecordErrorInvalidFile =>
      'This file can\'t be used. Choose a PDF, JPEG, or PNG file up to 10 MB.';

  @override
  String get healthRecordErrorInvalidData =>
      'Something went wrong. Please try again.';

  @override
  String get healthRecordErrorPermissionDenied =>
      'You don\'t have permission to do this.';

  @override
  String get healthRecordErrorUnauthenticated =>
      'Your session has expired. Please sign in again.';

  @override
  String get healthRecordErrorNotFound =>
      'This document is no longer available.';

  @override
  String get healthRecordErrorUnavailable =>
      'Check your connection and try again.';

  @override
  String get healthRecordErrorUnknown =>
      'Something went wrong. Please try again.';
}
