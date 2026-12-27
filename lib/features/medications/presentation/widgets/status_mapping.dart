import 'package:app_medicament/core/widgets/app_status.dart';
import 'package:app_medicament/features/medications/domain/entities/dose.dart';
import 'package:app_medicament/features/medications/domain/entities/medication.dart';

AppStatus doseAppStatus(DoseStatus status) => switch (status) {
  DoseStatus.pending => AppStatus.pending,
  DoseStatus.taken => AppStatus.taken,
  DoseStatus.unconfirmed => AppStatus.notConfirmed,
  DoseStatus.unknown => AppStatus.notConfirmed,
};

AppStatus medicationAppStatus(MedicationStatus status) => switch (status) {
  MedicationStatus.active => AppStatus.active,
  MedicationStatus.paused => AppStatus.paused,
  MedicationStatus.ended => AppStatus.ended,
  MedicationStatus.unknown => AppStatus.paused,
};
