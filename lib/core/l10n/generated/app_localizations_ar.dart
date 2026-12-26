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
}
