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
}
