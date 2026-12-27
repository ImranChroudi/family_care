import 'package:freezed_annotation/freezed_annotation.dart';

part 'dose.freezed.dart';

/// Dose status from docs/DATABASE.md. A missing confirmation is never taken.
enum DoseStatus {
  pending,
  taken,
  unconfirmed,
  unknown;

  static DoseStatus fromWireValue(Object? value) => switch (value) {
    'pending' => DoseStatus.pending,
    'taken' => DoseStatus.taken,
    'unconfirmed' => DoseStatus.unconfirmed,
    _ => DoseStatus.unknown,
  };
}

/// One scheduled dose for one date, written by Cloud Functions only.
@freezed
abstract class Dose with _$Dose {
  const factory Dose({
    required String id,
    required String medicationId,
    required String scheduleId,
    required String recipientId,
    required String medicationName,
    required String prescribedDosage,
    required List<String> caregiverUids,
    required DateTime scheduledAt,
    required String localDate,
    required DoseStatus status,
    String? confirmedByUid,
    DateTime? confirmedAt,
  }) = _Dose;
}
