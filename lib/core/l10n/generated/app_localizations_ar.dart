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
  String get signInTitle => 'تسجيل الدخول';

  @override
  String get signInSubtitle => 'سجّل الدخول لمتابعة رعاية عائلتك معًا.';

  @override
  String get signUpTitle => 'إنشاء حساب';

  @override
  String get signUpSubtitle => 'ابدأ مشاركة الرعاية مع عائلتك.';

  @override
  String get nameLabel => 'الاسم الكامل';

  @override
  String get emailLabel => 'البريد الإلكتروني';

  @override
  String get passwordLabel => 'كلمة المرور';

  @override
  String get signInButton => 'تسجيل الدخول';

  @override
  String get signUpButton => 'إنشاء الحساب';

  @override
  String get noAccountPrompt => 'جديد على FamilyCare؟';

  @override
  String get signUpLink => 'أنشئ حسابًا';

  @override
  String get haveAccountPrompt => 'لديك حساب بالفعل؟';

  @override
  String get signInLink => 'تسجيل الدخول';

  @override
  String get showPassword => 'إظهار كلمة المرور';

  @override
  String get hidePassword => 'إخفاء كلمة المرور';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get signingOut => 'جارٍ تسجيل الخروج…';

  @override
  String get nameRequired => 'أدخل اسمك الكامل.';

  @override
  String get emailRequired => 'أدخل بريدك الإلكتروني.';

  @override
  String get emailInvalid => 'أدخل بريدًا إلكترونيًا صالحًا.';

  @override
  String get passwordRequired => 'أدخل كلمة المرور.';

  @override
  String get passwordTooShort => 'استخدم 8 أحرف على الأقل.';

  @override
  String get authErrorInvalidCredentials =>
      'البريد الإلكتروني أو كلمة المرور غير صحيحة.';

  @override
  String get authErrorEmailAlreadyInUse =>
      'يوجد حساب بهذا البريد الإلكتروني بالفعل.';

  @override
  String get authErrorWeakPassword => 'اختر كلمة مرور أقوى.';

  @override
  String get authErrorInvalidInput => 'تحقق من بياناتك وحاول مرة أخرى.';

  @override
  String get authErrorVerificationRequired =>
      'تحقق من بريدك الإلكتروني لإكمال إنشاء حسابك.';

  @override
  String get authErrorNetwork => 'تحقق من اتصالك بالإنترنت وحاول مرة أخرى.';

  @override
  String get authErrorTooManyAttempts =>
      'محاولات كثيرة جدًا. يرجى الانتظار والمحاولة مرة أخرى.';

  @override
  String get authErrorUnknown => 'تعذر إكمال ذلك. يرجى المحاولة مرة أخرى.';

  @override
  String get startupErrorTitle => 'تعذر تشغيل التطبيق';

  @override
  String get startupErrorMessage => 'تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get startupConfigErrorMessage =>
      'لم يتم إعداد التطبيق بعد. تحقق من خطوات الإعداد وحاول مرة أخرى.';
}
