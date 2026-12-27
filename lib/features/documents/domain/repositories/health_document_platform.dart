import 'dart:typed_data';

enum HealthDocumentActionFailure { unavailable, failed, cancelled }

sealed class HealthDocumentActionResult {
  const HealthDocumentActionResult();
}

final class HealthDocumentActionSuccess extends HealthDocumentActionResult {
  const HealthDocumentActionSuccess();
}

final class HealthDocumentActionFailed extends HealthDocumentActionResult {
  const HealthDocumentActionFailed(this.failure);

  final HealthDocumentActionFailure failure;
}

/// Platform actions for viewing or saving documents without download URLs.
/// Implementations must keep temporary files in the app-private temp directory,
/// delete them after use, and clear all of them on sign out.
abstract interface class HealthDocumentPlatform {
  Future<HealthDocumentActionResult> openDocument({
    required String originalName,
    required String contentType,
    required Uint8List bytes,
  });

  Future<HealthDocumentActionResult> saveDocument({
    required String originalName,
    required String contentType,
    required Uint8List bytes,
  });

  Future<void> clearTemporaryFiles();
}
