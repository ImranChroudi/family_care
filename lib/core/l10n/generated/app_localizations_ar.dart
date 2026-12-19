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
}
