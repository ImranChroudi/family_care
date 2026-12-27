// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'FamilyCare';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navMedications => 'الأدوية';

  @override
  String get navFamily => 'العائلة';

  @override
  String get navAppointments => 'المواعيد';

  @override
  String get navProfile => 'الملف الشخصي';

  @override
  String get navHealthRecords => 'السجلات الصحية';

  @override
  String get placeholderMessage => 'هذا القسم قريبًا.';

  @override
  String get loading => 'جارٍ التحميل';

  @override
  String get errorTitle => 'حدث خطأ ما';

  @override
  String get errorMessage => 'يرجى المحاولة مرة أخرى.';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get statusTaken => 'تم التناول';

  @override
  String get statusDone => 'تم';

  @override
  String get statusCompleted => 'مكتمل';

  @override
  String get statusPending => 'قيد الانتظار';

  @override
  String get statusScheduled => 'مجدول';

  @override
  String get statusOpen => 'مفتوح';

  @override
  String get statusNeedsAttention => 'يحتاج إلى انتباه';

  @override
  String get statusNotConfirmed => 'لم يتم التأكيد';

  @override
  String get statusCancelled => 'ملغى';

  @override
  String get statusPaused => 'متوقف مؤقتًا';

  @override
  String get statusEnded => 'منتهي';

  @override
  String get startupNotConfiguredTitle => 'لم يتم إعداد Firebase';

  @override
  String get startupNotConfiguredMessage =>
      'شغّل محاكيات Firebase المحلية ثم شغّل التطبيق باستخدام USE_FIREBASE_EMULATORS=true.';

  @override
  String get startupInitFailedTitle => 'فشل تهيئة Firebase';

  @override
  String get startupInitFailedMessage =>
      'تأكد من تشغيل محاكيات Firebase ثم حاول مرة أخرى.';

  @override
  String get emulatorCheckEntry => 'فحص المحاكيات (تصحيح)';

  @override
  String get emulatorCheckTitle => 'فحص المحاكيات (مؤقت)';

  @override
  String get emulatorCheckWarning =>
      'فحص تصحيح مؤقت. غير متاح في إصدارات الإنتاج.';

  @override
  String get emulatorCheckDescription =>
      'تحقق من تسجيل الدخول المجهول وFirestore وCloud Functions والتخزين عبر المحاكيات المحلية.';

  @override
  String get emulatorCheckRun => 'تشغيل الفحص';

  @override
  String get emulatorCheckAuth => 'تسجيل الدخول المجهول';

  @override
  String get emulatorCheckFirestore => 'الكتابة والقراءة في Firestore';

  @override
  String get emulatorCheckFunctions => 'اختبار Cloud Functions ping';

  @override
  String get emulatorCheckStorage => 'رفع ملف إلى التخزين';

  @override
  String get emulatorCheckPassed => 'نجح';

  @override
  String get emulatorCheckFailed => 'فشل';

  @override
  String get emulatorCheckRunning => 'جارٍ التشغيل...';

  @override
  String get emulatorCheckNotStarted => 'لم يبدأ';

  @override
  String get signInTitle => 'تسجيل الدخول';

  @override
  String get signInSubtitle => 'مرحبًا بعودتك إلى FamilyCare';

  @override
  String get signUpTitle => 'إنشاء حساب';

  @override
  String get signUpSubtitle => 'ابدأ بمشاركة الرعاية مع عائلتك.';

  @override
  String get nameLabel => 'الاسم الكامل';

  @override
  String get emailLabel => 'البريد الإلكتروني';

  @override
  String get passwordLabel => 'كلمة المرور';

  @override
  String get signInButton => 'تسجيل الدخول';

  @override
  String get signUpButton => 'إنشاء حساب';

  @override
  String get signUpLink => 'إنشاء حساب';

  @override
  String get signInLink => 'العودة إلى تسجيل الدخول';

  @override
  String get forgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get passwordHelper => '6 أحرف على الأقل.';

  @override
  String get verificationEmailNotice =>
      'سنرسل رسالة تحقق إلى بريدك الإلكتروني بعد إنشاء الحساب.';

  @override
  String get showPassword => 'إظهار كلمة المرور';

  @override
  String get hidePassword => 'إخفاء كلمة المرور';

  @override
  String get nameRequired => 'أدخل اسمك الكامل.';

  @override
  String get nameTooLong => 'يجب ألا يتجاوز الاسم 100 حرف.';

  @override
  String get emailRequired => 'أدخل بريدك الإلكتروني.';

  @override
  String get emailInvalid => 'أدخل بريدًا إلكترونيًا صالحًا.';

  @override
  String get passwordRequired => 'أدخل كلمة المرور.';

  @override
  String get passwordTooShort =>
      'يجب أن تتكون كلمة المرور من 6 أحرف على الأقل.';

  @override
  String get authErrorInvalidEmail => 'البريد الإلكتروني غير صالح.';

  @override
  String get authErrorWeakPassword =>
      'كلمة المرور ضعيفة جدًا. استخدم 6 أحرف على الأقل.';

  @override
  String get authErrorEmailInUse => 'يوجد حساب مسجل بهذا البريد الإلكتروني.';

  @override
  String get authErrorWrongPassword =>
      'كلمة المرور غير صحيحة. يرجى المحاولة مرة أخرى.';

  @override
  String get authErrorUserNotFound =>
      'لم يتم العثور على حساب لهذا البريد الإلكتروني.';

  @override
  String get authErrorInvalidCredentials =>
      'البريد الإلكتروني أو كلمة المرور غير صحيحة.';

  @override
  String get authErrorUserDisabled => 'تم تعطيل هذا الحساب.';

  @override
  String get authErrorTooManyRequests =>
      'محاولات كثيرة جدًا. يرجى الانتظار والمحاولة مرة أخرى.';

  @override
  String get authErrorNetwork => 'تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get authErrorUnknown => 'حدث خطأ ما. يرجى المحاولة مرة أخرى.';

  @override
  String get forgotPasswordTitle => 'إعادة تعيين كلمة المرور';

  @override
  String get forgotPasswordDescription =>
      'أدخل بريدك الإلكتروني وسنرسل لك رابطًا لإعادة تعيين كلمة المرور.';

  @override
  String get sendResetLink => 'إرسال رابط الإعادة';

  @override
  String get cancel => 'إلغاء';

  @override
  String get close => 'إغلاق';

  @override
  String get resetLinkSentTitle => 'تحقق من بريدك الإلكتروني';

  @override
  String get resetLinkSentMessage =>
      'إذا كان هناك حساب لهذا البريد، فقد تم إرسال رابط لإعادة تعيين كلمة المرور.';

  @override
  String get emailVerificationBannerTitle => 'تحقق من بريدك الإلكتروني';

  @override
  String get emailVerificationBannerMessage =>
      'أرسلنا رابط تحقق إلى بريدك الإلكتروني. يمكنك متابعة استخدام التطبيق قبل التحقق.';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get signOutError => 'تعذر تسجيل الخروج. يرجى المحاولة مرة أخرى.';

  @override
  String get sessionErrorTitle => 'تعذر تحميل حسابك';

  @override
  String get sessionErrorMessage => 'تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get recipientSetupTitle => 'الشخص محل الرعاية';

  @override
  String get recipientSetupHeading => 'من الذي تعتني به؟';

  @override
  String get recipientSetupIntro => 'أدخل اسمه وطريقة قرابتك به.';

  @override
  String setupStepIndicator(int current, int total) {
    return 'الخطوة $current من $total';
  }

  @override
  String get recipientNameLabel => 'اسم الشخص محل الرعاية';

  @override
  String get recipientNameRequired => 'أدخل اسم الشخص محل الرعاية.';

  @override
  String get recipientNameTooLong => 'يجب ألا يتجاوز الاسم 100 حرف.';

  @override
  String get relationshipLabel => 'صلة القرابة';

  @override
  String get relationshipRequired => 'اختر صلة القرابة.';

  @override
  String get relationshipDad => 'الأب';

  @override
  String get relationshipMom => 'الأم';

  @override
  String get relationshipParent => 'أحد الوالدين';

  @override
  String get relationshipPartner => 'الشريك';

  @override
  String get relationshipOtherLovedOne => 'شخص عزيز آخر';

  @override
  String get relationshipCustomLabel => 'صلة القرابة';

  @override
  String get relationshipCustomHelper => 'مثال: الجدة، العم، صديق';

  @override
  String get relationshipCustomRequired => 'اذكر صلة القرابة.';

  @override
  String get relationshipTooLong => 'يجب ألا تتجاوز صلة القرابة 40 حرفًا.';

  @override
  String familyOfName(String name) {
    return 'عائلة $name';
  }

  @override
  String get saveAndContinue => 'حفظ ومتابعة';

  @override
  String get careSpaceErrorInvalidInput => 'تحقق من البيانات وحاول مرة أخرى.';

  @override
  String get careSpaceErrorAlreadyHasSpace =>
      'توجد بالفعل مساحة رعاية لهذا الحساب.';

  @override
  String get careSpaceErrorUnauthenticated =>
      'انتهت جلستك. يرجى تسجيل الدخول مرة أخرى.';

  @override
  String get careSpaceErrorPermissionDenied => 'ليس لديك إذن للقيام بذلك.';

  @override
  String get careSpaceErrorUnavailable => 'تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get careSpaceErrorInvalidData => 'حدث خطأ ما. يرجى المحاولة مرة أخرى.';

  @override
  String get careSpaceErrorUnknown => 'حدث خطأ ما. يرجى المحاولة مرة أخرى.';

  @override
  String get inviteFamilyTitle => 'دعوة العائلة';

  @override
  String get skipForNow => 'تخطي الآن';

  @override
  String get dadsViewTitle => 'واجهة الشخص محل الرعاية';

  @override
  String get dadsViewPlaceholderMessage =>
      'ستظهر واجهة الشخص محل الرعاية قريبًا.';

  @override
  String homeGreeting(String name) {
    return 'مرحبًا، $name';
  }

  @override
  String get homeCareProfileTitle => 'بطاقة الرعاية';

  @override
  String homeRelationship(String relationship) {
    return 'صلة القرابة: $relationship';
  }

  @override
  String get homeCareProfileLoadError =>
      'تعذر تحميل بطاقة الرعاية. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get homeNoCareRecipient =>
      'لم يتم إعداد شخص محل رعاية لهذه العائلة بعد.';

  @override
  String get homeComingSoonMessage =>
      'ستظهر ملخصات الأدوية والمهام والمواعيد هنا قريبًا.';

  @override
  String get inviteFamilyHeading => 'ادعُ عائلتك';

  @override
  String get inviteFamilyIntro =>
      'أضف أفراد العائلة عبر البريد الإلكتروني. يمكنك دعوة عدة أشخاص وإزالة أي شخص قبل الإرسال.';

  @override
  String get inviteFamilyLocalNote =>
      'التطوير المحلي: تُطبع روابط الدعوة في سجل محاكي Functions بدلًا من إرسالها بالبريد.';

  @override
  String get inviteEmailLabel => 'البريد الإلكتروني';

  @override
  String get inviteEmailHelper => 'تُرسل الدعوات عند الضغط على متابعة.';

  @override
  String get inviteAddButton => 'إضافة';

  @override
  String get inviteEmailRequired => 'أدخل بريدًا إلكترونيًا.';

  @override
  String get inviteEmailInvalid => 'أدخل بريدًا إلكترونيًا صالحًا.';

  @override
  String get inviteEmailTooLong =>
      'يجب ألا يتجاوز البريد الإلكتروني 254 حرفًا.';

  @override
  String get inviteEmailDuplicate =>
      'هذا البريد الإلكتروني موجود في القائمة بالفعل.';

  @override
  String get inviteFamilyEmptyList => 'لم يُضف أي أفراد للعائلة بعد.';

  @override
  String get inviteRemoveEmailTooltip => 'إزالة البريد الإلكتروني';

  @override
  String get inviteContinueButton => 'متابعة';

  @override
  String get inviteErrorInvalidInput =>
      'تحقق من عناوين البريد الإلكتروني وحاول مرة أخرى.';

  @override
  String get inviteErrorInvalidInvitation =>
      'لا يمكن استخدام هذه الدعوة. ربما انتهت صلاحيتها أو أُلغيت أو أن حسابك ينتمي بالفعل إلى عائلة أخرى.';

  @override
  String get inviteErrorWrongAccount =>
      'سجّل الدخول بالبريد الإلكتروني الذي تلقيت عليه الدعوة وتحقق منه أولًا.';

  @override
  String get inviteErrorPermissionDenied => 'ليس لديك إذن للقيام بذلك.';

  @override
  String get inviteErrorAlreadyPending =>
      'توجد دعوة قيد الانتظار لهذا البريد الإلكتروني بالفعل.';

  @override
  String get inviteErrorUnauthenticated =>
      'انتهت جلستك. يرجى تسجيل الدخول مرة أخرى.';

  @override
  String get inviteErrorUnavailable => 'تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get inviteErrorInvalidData => 'حدث خطأ ما. يرجى المحاولة مرة أخرى.';

  @override
  String get inviteErrorUnknown => 'حدث خطأ ما. يرجى المحاولة مرة أخرى.';

  @override
  String get familyPendingInvitationsTitle => 'الدعوات قيد الانتظار';

  @override
  String get familyNoPendingInvitations => 'لا توجد دعوات قيد الانتظار.';

  @override
  String get familyInvitationsLoadError =>
      'تعذر تحميل الدعوات. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get familyRevoke => 'إلغاء';

  @override
  String get familyRevoking => 'جارٍ الإلغاء...';

  @override
  String get familyRevokeConfirmTitle => 'إلغاء الدعوة؟';

  @override
  String familyRevokeConfirmMessage(String email) {
    return 'إلغاء دعوة $email؟ لن يتمكن من الانضمام بعد الآن.';
  }

  @override
  String get familyRevokeConfirmButton => 'إلغاء';

  @override
  String get acceptInvitationTitle => 'انضم إلى عائلتك';

  @override
  String get acceptInvitationIntro =>
      'الصق رابط الدعوة أو الرمز الذي تلقيته للانضمام إلى مساحة الرعاية الخاصة بعائلتك.';

  @override
  String get acceptInvitationCodeLabel => 'رابط الدعوة أو الرمز';

  @override
  String get acceptInvitationCodeRequired => 'الصق رابط الدعوة أو الرمز.';

  @override
  String get acceptInvitationCodeInvalid =>
      'لا يبدو هذا الرابط أو الرمز صحيحًا. تحقق منه وحاول مرة أخرى.';

  @override
  String get acceptInvitationButton => 'قبول الدعوة';

  @override
  String get acceptInvitationVerificationRequired =>
      'تحقق من بريدك الإلكتروني قبل قبول هذه الدعوة.';

  @override
  String get recipientSetupHaveInvitation => 'لديك دعوة؟ انضم إلى عائلة';

  @override
  String get statusActive => 'نشط';

  @override
  String get offlineBannerMessage =>
      'أنت غير متصل بالإنترنت. لن تُحفظ التغييرات.';

  @override
  String get medicationsTabAll => 'كل الأدوية';

  @override
  String get medicationsTabToday => 'جدول اليوم';

  @override
  String get medicationsTabHistory => 'السجل';

  @override
  String get medicationsAddMedication => 'إضافة دواء';

  @override
  String get medicationsListEmptyTitle => 'لا توجد أدوية بعد';

  @override
  String get medicationsListEmptyMessage => 'أضف دواءً ليظهر هنا.';

  @override
  String get medicationsListLoadError =>
      'تعذر تحميل الأدوية. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get medicationNoActiveSchedules => 'لا توجد أوقات نشطة';

  @override
  String get medicationsTodayEmptyTitle => 'لا توجد جرعات اليوم';

  @override
  String get medicationsTodayEmptyMessage =>
      'لا توجد جرعات مجدولة لهذا اليوم. يمكنك إضافة دواء للبدء.';

  @override
  String get medicationsHistoryEmptyTitle => 'لا توجد جرعات سابقة';

  @override
  String get medicationsHistoryEmptyMessage =>
      'ستظهر هنا جرعات الأيام السابقة.';

  @override
  String get medicationsDosesLoadError =>
      'تعذر تحميل الجرعات. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get medicationsCareProfileLoadError =>
      'تعذر تحميل ملف الرعاية. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get medicationsLoadMore => 'تحميل المزيد';

  @override
  String get medicationsLoadingMore => 'جارٍ تحميل المزيد...';

  @override
  String get medicationsGroupMorning => 'الصباح';

  @override
  String get medicationsGroupAfternoon => 'بعد الظهر';

  @override
  String get medicationsGroupEvening => 'المساء';

  @override
  String get medicationsGroupNight => 'الليل';

  @override
  String get medicationsConfirm => 'تأكيد';

  @override
  String get medicationsConfirming => 'جارٍ التأكيد...';

  @override
  String medicationsConfirmedBy(String name, String time) {
    return 'تم التأكيد بواسطة $name، $time';
  }

  @override
  String medicationsConfirmedByUnknown(String time) {
    return 'تم التأكيد بواسطة أحد أفراد العائلة، $time';
  }

  @override
  String medicationsConfirmedByNoTime(String name) {
    return 'تم التأكيد بواسطة $name';
  }

  @override
  String get medicationsConfirmedByUnknownNoTime =>
      'تم التأكيد بواسطة أحد أفراد العائلة';

  @override
  String medicationsAssignedCaregivers(String names) {
    return 'مقدمو الرعاية المسؤولون: $names';
  }

  @override
  String medicationsTimeZoneNote(String timeZone) {
    return 'الأوقات معروضة بتوقيت $timeZone';
  }

  @override
  String get medicationsUnknownMember => 'أحد أفراد العائلة';

  @override
  String get medicationsViewDetails => 'عرض التفاصيل';

  @override
  String get medicationsDoseConfirmed => 'تم تأكيد الجرعة.';

  @override
  String get medicationDetailsTitle => 'تفاصيل الدواء';

  @override
  String get medicationEditTitle => 'تعديل الدواء';

  @override
  String get medicationAddTitle => 'إضافة دواء';

  @override
  String get medicationLoadError =>
      'تعذر تحميل هذا الدواء. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get medicationNotFound => 'هذا الدواء لم يعد متاحًا.';

  @override
  String get medicationEdit => 'تعديل';

  @override
  String get medicationExactNote =>
      'أدخل التفاصيل كما هي مكتوبة على الوصفة الطبية تمامًا.';

  @override
  String get medicationSectionPrescription => 'تفاصيل الوصفة الطبية';

  @override
  String get medicationSectionSchedules => 'الجداول';

  @override
  String get medicationSectionTimes => 'أوقات الجرعات';

  @override
  String get medicationSectionCaregivers => 'مقدمو الرعاية المسؤولون';

  @override
  String get medicationSectionRecentDoses => 'الجرعات الأخيرة';

  @override
  String get medicationNoRecentDoses => 'لم تُسجل أي جرعات بعد.';

  @override
  String get medicationRecentDosesLoadError => 'تعذر تحميل الجرعات الأخيرة.';

  @override
  String get medicationNameLabel => 'اسم الدواء';

  @override
  String get medicationDosageLabel => 'الجرعة الموصوفة';

  @override
  String get medicationInstructionsLabel => 'التعليمات (اختياري)';

  @override
  String get medicationStatusLabel => 'الحالة';

  @override
  String medicationStartsOn(String date) {
    return 'يبدأ في $date';
  }

  @override
  String medicationEndsOn(String date) {
    return 'ينتهي في $date';
  }

  @override
  String get medicationScheduleActive => 'نشط';

  @override
  String get medicationScheduleInactive => 'لم يعد نشطًا';

  @override
  String get medicationSave => 'حفظ الدواء';

  @override
  String get medicationSaving => 'جارٍ الحفظ...';

  @override
  String get medicationNameRequired => 'أدخل اسم الدواء.';

  @override
  String get medicationNameTooLong => 'يجب ألا يتجاوز اسم الدواء 120 حرفًا.';

  @override
  String get medicationDosageRequired => 'أدخل الجرعة الموصوفة.';

  @override
  String get medicationDosageTooLong =>
      'يجب ألا تتجاوز الجرعة الموصوفة 120 حرفًا.';

  @override
  String get medicationInstructionsTooLong =>
      'يجب ألا تتجاوز التعليمات 500 حرف.';

  @override
  String get medicationTimeLabel => 'الوقت';

  @override
  String get medicationChooseTime => 'اختر الوقت';

  @override
  String get medicationAddTime => 'إضافة وقت آخر';

  @override
  String get medicationRemoveTime => 'إزالة الوقت';

  @override
  String get medicationTimeRequired => 'اختر وقتًا.';

  @override
  String get medicationRecurrenceLabel => 'التكرار';

  @override
  String get medicationRecurrenceDaily => 'كل يوم';

  @override
  String get medicationRecurrenceWeekdays => 'أيام محددة';

  @override
  String get medicationWeekdaysRequired => 'اختر يومًا واحدًا على الأقل.';

  @override
  String get medicationScheduleRequired => 'أضف وقتًا واحدًا على الأقل.';

  @override
  String get medicationScheduleLimit =>
      'يمكنك إضافة 4 جداول كحد أقصى، بما في ذلك الجداول القديمة.';

  @override
  String get medicationScheduleDuplicate => 'هذا الوقت مضاف بالفعل.';

  @override
  String get medicationCaregiversHelper => 'اختر من هو مسؤول عن هذا الدواء.';

  @override
  String get medicationCaregiversRequired =>
      'اختر مقدم رعاية واحدًا على الأقل.';

  @override
  String get medicationCaregiversLimit =>
      'يمكنك اختيار 5 مقدمي رعاية كحد أقصى.';

  @override
  String get medicationCaregiversLoadError =>
      'تعذر تحميل أفراد العائلة. حاول مرة أخرى.';

  @override
  String get medicationDiscardTitle => 'تجاهل التغييرات؟';

  @override
  String get medicationDiscardMessage => 'لم تُحفظ تغييراتك.';

  @override
  String get medicationDiscardConfirm => 'تجاهل';

  @override
  String get medicationKeepEditing => 'متابعة التعديل';

  @override
  String get medicationErrorInvalidInput => 'تحقق من التفاصيل وحاول مرة أخرى.';

  @override
  String get medicationErrorInvalidData =>
      'حدث خطأ ما. يرجى المحاولة مرة أخرى.';

  @override
  String get medicationErrorPermissionDenied => 'ليس لديك إذن للقيام بذلك.';

  @override
  String get medicationErrorUnauthenticated =>
      'انتهت جلستك. يرجى تسجيل الدخول مرة أخرى.';

  @override
  String get medicationErrorNotFound => 'هذا العنصر لم يعد متاحًا.';

  @override
  String get medicationErrorDoseNotPending =>
      'لم يعد بالإمكان تأكيد هذه الجرعة. حدّث الصفحة لمعرفة حالتها الحالية.';

  @override
  String get medicationErrorUnavailable => 'تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get medicationErrorUnknown => 'حدث خطأ ما. يرجى المحاولة مرة أخرى.';

  @override
  String get weekdayMon => 'إثنين';

  @override
  String get weekdayTue => 'ثلاثاء';

  @override
  String get weekdayWed => 'أربعاء';

  @override
  String get weekdayThu => 'خميس';

  @override
  String get weekdayFri => 'جمعة';

  @override
  String get weekdaySat => 'سبت';

  @override
  String get weekdaySun => 'أحد';

  @override
  String get familyMembersTitle => 'أفراد العائلة';

  @override
  String get familyMembersLoadError =>
      'تعذر تحميل أفراد العائلة. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get familyNoMembers => 'لا يوجد أفراد عائلة لعرضهم.';

  @override
  String get familyRoleAdmin => 'المسؤول';

  @override
  String get familyRoleCaregiver => 'مقدم الرعاية';

  @override
  String get familyRoleCareRecipient => 'متلقي الرعاية';

  @override
  String get familyRoleUnknown => 'فرد من العائلة';

  @override
  String get familyTasksTitle => 'مهام العائلة';

  @override
  String get familyTasksLoadError =>
      'تعذر تحميل المهام. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get familyNoTasksTitle => 'لا توجد مهام بعد';

  @override
  String get familyNoTasksMessage => 'أضف مهمة لمشاركة المسؤوليات مع عائلتك.';

  @override
  String get familyAddTask => 'إضافة مهمة';

  @override
  String get familyTaskAdded => 'تمت إضافة المهمة.';

  @override
  String get taskTitleLabel => 'العنوان';

  @override
  String get taskTitleRequired => 'أدخل عنوان المهمة.';

  @override
  String get taskTitleTooLong => 'يجب ألا يتجاوز العنوان 120 حرفًا.';

  @override
  String get taskAssigneeLabel => 'إسناد إلى';

  @override
  String get taskAssigneeRequired => 'اختر فردًا من العائلة.';

  @override
  String get taskDueLabel => 'الاستحقاق';

  @override
  String get taskDueNone => 'بدون تاريخ استحقاق';

  @override
  String get taskDueToday => 'اليوم';

  @override
  String get taskDueTomorrow => 'غدًا';

  @override
  String get taskDueThisWeek => 'هذا الأسبوع';

  @override
  String get taskDuePickDate => 'اختر تاريخًا';

  @override
  String get taskDueTodayLabel => 'مستحقة اليوم';

  @override
  String get taskDueTomorrowLabel => 'مستحقة غدًا';

  @override
  String taskDueOn(String date) {
    return 'مستحقة في $date';
  }

  @override
  String get taskUnassigned => 'غير مسندة';

  @override
  String get taskAssignButton => 'إسناد';

  @override
  String get taskAssigning => 'جارٍ الإسناد...';

  @override
  String taskMarkDoneSemantics(String title) {
    return 'تحديد $title كمكتملة';
  }

  @override
  String taskReopenSemantics(String title) {
    return 'إعادة فتح $title';
  }

  @override
  String get taskErrorInvalidInput => 'تحقق من التفاصيل وحاول مرة أخرى.';

  @override
  String get taskErrorInvalidData => 'حدث خطأ ما. يرجى المحاولة مرة أخرى.';

  @override
  String get taskErrorPermissionDenied => 'ليس لديك إذن للقيام بذلك.';

  @override
  String get taskErrorUnauthenticated =>
      'انتهت جلستك. يرجى تسجيل الدخول مرة أخرى.';

  @override
  String get taskErrorUnavailable => 'تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get taskErrorUnknown => 'حدث خطأ ما. يرجى المحاولة مرة أخرى.';

  @override
  String get appointmentErrorInvalidInput => 'تحقق من التفاصيل وحاول مرة أخرى.';

  @override
  String get appointmentErrorInvalidData =>
      'حدث خطأ ما. يرجى المحاولة مرة أخرى.';

  @override
  String get appointmentErrorPermissionDenied => 'ليس لديك إذن للقيام بذلك.';

  @override
  String get appointmentErrorUnauthenticated =>
      'انتهت جلستك. يرجى تسجيل الدخول مرة أخرى.';

  @override
  String get appointmentErrorNotFound => 'هذا الموعد لم يعد متاحًا.';

  @override
  String get appointmentErrorUnavailable => 'تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get appointmentErrorUnknown => 'حدث خطأ ما. يرجى المحاولة مرة أخرى.';

  @override
  String appointmentsTimeZoneNote(String timeZone) {
    return 'تُعرض الأوقات بتوقيت $timeZone';
  }

  @override
  String get appointmentsAddAppointment => 'إضافة موعد';

  @override
  String get appointmentsTabUpcoming => 'القادمة';

  @override
  String get appointmentsTabPast => 'الزيارات السابقة';

  @override
  String get appointmentsListLoadError =>
      'تعذر تحميل المواعيد. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get appointmentsUpcomingEmptyTitle => 'لا توجد مواعيد قادمة';

  @override
  String get appointmentsUpcomingEmptyMessage =>
      'أضف موعدًا لتتمكن عائلتك من التخطيط معًا.';

  @override
  String get appointmentsPastEmptyTitle => 'لا توجد زيارات سابقة بعد';

  @override
  String get appointmentsPastEmptyMessage =>
      'ستظهر هنا الزيارات المكتملة والمواعيد التي مضى وقتها.';

  @override
  String get appointmentDetailsTitle => 'تفاصيل الموعد';

  @override
  String get appointmentLoadError => 'تعذر تحميل هذا الموعد. حاول مرة أخرى.';

  @override
  String get appointmentNotFound => 'هذا الموعد لم يعد متاحًا.';

  @override
  String get appointmentAddTitle => 'إضافة موعد';

  @override
  String get appointmentFormNameLabel => 'اسم الموعد';

  @override
  String get appointmentFormDoctorLabel => 'الطبيب (اختياري)';

  @override
  String get appointmentFormLocationLabel => 'المكان (اختياري)';

  @override
  String get appointmentFormDateLabel => 'التاريخ';

  @override
  String get appointmentFormTimeLabel => 'الوقت';

  @override
  String get appointmentFormCaregiversLabel => 'مرافقو الرعاية';

  @override
  String get appointmentFormCaregiversHelper => 'اختر من سيرافق متلقي الرعاية.';

  @override
  String get appointmentFormNotesLabel => 'ملاحظات (اختياري)';

  @override
  String get appointmentFormPickDate => 'اختر التاريخ';

  @override
  String get appointmentFormPickTime => 'اختر الوقت';

  @override
  String get appointmentFormSave => 'حفظ الموعد';

  @override
  String get appointmentFormSaving => 'جارٍ الحفظ...';

  @override
  String get appointmentNameRequired => 'أدخل اسم الموعد.';

  @override
  String get appointmentNameTooLong => 'يجب ألا يتجاوز اسم الموعد 120 حرفًا.';

  @override
  String get appointmentDoctorTooLong => 'يجب ألا يتجاوز اسم الطبيب 120 حرفًا.';

  @override
  String get appointmentLocationTooLong => 'يجب ألا يتجاوز المكان 200 حرف.';

  @override
  String get appointmentNotesTooLong => 'يجب ألا تتجاوز الملاحظات 1000 حرف.';

  @override
  String get appointmentDateRequired => 'اختر تاريخًا.';

  @override
  String get appointmentTimeRequired => 'اختر وقتًا.';

  @override
  String get appointmentCaregiversRequired => 'اختر مرافقًا واحدًا على الأقل.';

  @override
  String get appointmentCaregiversLimit => 'يمكنك اختيار 5 مرافقين كحد أقصى.';

  @override
  String get appointmentCaregiversLoadError =>
      'تعذر تحميل أفراد العائلة. حاول مرة أخرى.';

  @override
  String get appointmentAdded => 'تمت إضافة الموعد.';

  @override
  String get appointmentDiscardTitle => 'تجاهل التغييرات؟';

  @override
  String get appointmentDiscardMessage => 'لم تُحفظ تغييراتك.';

  @override
  String get appointmentDiscardConfirm => 'تجاهل';

  @override
  String get appointmentKeepEditing => 'متابعة التعديل';

  @override
  String get appointmentMarkDone => 'تحديد الموعد كمكتمل';

  @override
  String get appointmentMarkingDone => 'جارٍ التحديد...';

  @override
  String get appointmentDoneSnackbar => 'تم تحديد الموعد كمكتمل.';

  @override
  String appointmentCompletedBy(String name, String dateTime) {
    return 'تم التحديد بواسطة $name في $dateTime';
  }

  @override
  String get appointmentUnknownMember => 'فرد من العائلة';

  @override
  String get appointmentNamesSeparator => '، ';

  @override
  String appointmentDoctorLine(String name) {
    return 'الطبيب: $name';
  }

  @override
  String appointmentLocationLine(String location) {
    return 'المكان: $location';
  }

  @override
  String appointmentAccompanyingLine(String names) {
    return 'المرافقون: $names';
  }

  @override
  String appointmentDateTime(String date, String time) {
    return '$date في $time';
  }

  @override
  String get appointmentDateTimeLabel => 'التاريخ والوقت';

  @override
  String get appointmentTimeZoneLabel => 'المنطقة الزمنية';

  @override
  String get appointmentDoctorLabel => 'الطبيب';

  @override
  String get appointmentLocationLabel => 'المكان';

  @override
  String get appointmentNotesLabel => 'ملاحظات';

  @override
  String get appointmentAccompanyingLabel => 'مرافقو الرعاية';

  @override
  String get healthRecordsPrivacyTitle => 'سجلات خاصة';

  @override
  String get healthRecordsPrivacyNote =>
      'لا يمكن رؤية هذه السجلات إلا لمسؤولي العائلة ومقدمي الرعاية فيها.';

  @override
  String get healthRecordsCategoriesTitle => 'الفئات';

  @override
  String get healthRecordsCategoryPrescription => 'الوصفات الطبية';

  @override
  String get healthRecordsCategoryDoctorNote => 'ملاحظات الطبيب';

  @override
  String get healthRecordsCategoryMedicalHistory => 'التاريخ الطبي';

  @override
  String get healthRecordsCategoryOther => 'أخرى';

  @override
  String get healthRecordsEmptyTitle => 'لا توجد سجلات صحية بعد';

  @override
  String get healthRecordsEmptyMessage =>
      'ستظهر هنا المستندات المضافة إلى المواعيد المكتملة.';

  @override
  String get healthRecordsLoadError =>
      'تعذر تحميل السجلات الصحية. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String healthRecordsOpenAppointment(String title) {
    return 'فتح تفاصيل موعد $title';
  }

  @override
  String get healthDocumentsTitle => 'المستندات المرتبطة';

  @override
  String get healthDocumentsAdd => 'إضافة مستند';

  @override
  String get healthDocumentsEmpty =>
      'لا توجد مستندات بعد. أضف وصفة طبية أو ملاحظة طبيب أو مستندًا آخر.';

  @override
  String get healthDocumentsLoadError =>
      'تعذر تحميل المستندات. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get healthDocumentUploadTitle => 'رفع مستند';

  @override
  String get healthDocumentTitleLabel => 'العنوان';

  @override
  String get healthDocumentTitleRequired => 'أدخل عنوانًا.';

  @override
  String get healthDocumentTitleTooLong => 'يجب ألا يتجاوز العنوان 255 حرفًا.';

  @override
  String get healthDocumentCategoryLabel => 'الفئة';

  @override
  String get healthDocumentSelectedFile => 'الملف المحدد';

  @override
  String get healthDocumentUploadHelper =>
      'PDF أو JPEG أو PNG، بحد أقصى 10 ميغابايت.';

  @override
  String get healthDocumentUploadButton => 'رفع';

  @override
  String get healthDocumentUploading => 'جارٍ الرفع...';

  @override
  String get healthDocumentUploaded => 'تم رفع المستند.';

  @override
  String healthDocumentViewTooltip(String name) {
    return 'عرض $name';
  }

  @override
  String healthDocumentDownloadTooltip(String name) {
    return 'تنزيل $name';
  }

  @override
  String healthDocumentRemoveTooltip(String name) {
    return 'إزالة $name';
  }

  @override
  String get healthDocumentDownloaded => 'تم حفظ المستند.';

  @override
  String get healthDocumentRemoveTitle => 'إزالة المستند؟';

  @override
  String healthDocumentRemoveMessage(String title) {
    return 'إزالة \"$title\"؟ سيؤدي هذا إلى حذف المستند لدى جميع أفراد عائلتك.';
  }

  @override
  String get healthDocumentRemoveConfirm => 'إزالة';

  @override
  String get healthDocumentRemoved => 'تمت إزالة المستند.';

  @override
  String healthDocumentPreviewSemantics(String name) {
    return 'معاينة $name';
  }

  @override
  String get healthDocumentNoPreview => 'المعاينة غير متاحة لهذا المستند.';

  @override
  String get healthRecordErrorInvalidInput =>
      'تحقق من التفاصيل وحاول مرة أخرى.';

  @override
  String get healthRecordErrorInvalidFile =>
      'لا يمكن استخدام هذا الملف. اختر ملف PDF أو JPEG أو PNG بحد أقصى 10 ميغابايت.';

  @override
  String get healthRecordErrorInvalidData =>
      'حدث خطأ ما. يرجى المحاولة مرة أخرى.';

  @override
  String get healthRecordErrorPermissionDenied => 'ليس لديك إذن للقيام بذلك.';

  @override
  String get healthRecordErrorUnauthenticated =>
      'انتهت جلستك. يرجى تسجيل الدخول مرة أخرى.';

  @override
  String get healthRecordErrorNotFound => 'هذا المستند لم يعد متاحًا.';

  @override
  String get healthRecordErrorUnavailable => 'تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get healthRecordErrorUnknown => 'حدث خطأ ما. يرجى المحاولة مرة أخرى.';
}
