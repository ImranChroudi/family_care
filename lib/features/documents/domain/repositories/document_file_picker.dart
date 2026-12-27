import 'package:app_medicament/features/documents/domain/repositories/health_record_repository.dart';
import 'package:app_medicament/features/documents/domain/value_objects/health_record_draft.dart';

sealed class DocumentPickResult {
  const DocumentPickResult();
}

final class DocumentPicked extends DocumentPickResult {
  const DocumentPicked(this.document);

  final PickedHealthDocument document;
}

final class DocumentPickCancelled extends DocumentPickResult {
  const DocumentPickCancelled();
}

final class DocumentPickFailed extends DocumentPickResult {
  const DocumentPickFailed(this.code);

  final HealthRecordFailureCode code;
}

/// Injectable file-picker abstraction so tests and future platform packages
/// can be swapped without touching presentation logic.
abstract interface class DocumentFilePicker {
  Future<DocumentPickResult> pickDocument();
}
