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
}
