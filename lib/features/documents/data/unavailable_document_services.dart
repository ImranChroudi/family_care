import 'dart:typed_data';

import 'package:app_medicament/features/documents/domain/repositories/document_file_picker.dart';
import 'package:app_medicament/features/documents/domain/repositories/health_document_platform.dart';
import 'package:app_medicament/features/documents/domain/repositories/health_record_repository.dart';

/// Default placeholder until platform packages are approved (Task 12b).
class UnavailableDocumentFilePicker implements DocumentFilePicker {
  const UnavailableDocumentFilePicker();

  @override
  Future<DocumentPickResult> pickDocument() async {
    return const DocumentPickFailed(HealthRecordFailureCode.unavailable);
  }
}

/// Default placeholder until platform packages are approved (Task 12b).
class UnavailableHealthDocumentPlatform implements HealthDocumentPlatform {
  const UnavailableHealthDocumentPlatform();

  @override
  Future<HealthDocumentActionResult> openDocument({
    required String originalName,
    required String contentType,
    required Uint8List bytes,
  }) async {
    return const HealthDocumentActionFailed(
      HealthDocumentActionFailure.unavailable,
    );
  }

  @override
  Future<HealthDocumentActionResult> saveDocument({
    required String originalName,
    required String contentType,
    required Uint8List bytes,
  }) async {
    return const HealthDocumentActionFailed(
      HealthDocumentActionFailure.unavailable,
    );
  }

  @override
  Future<void> clearTemporaryFiles() async {}
}
