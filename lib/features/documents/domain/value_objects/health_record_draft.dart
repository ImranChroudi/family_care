import 'dart:typed_data';

import 'package:app_medicament/features/documents/domain/entities/health_record.dart';
import 'package:app_medicament/features/documents/domain/entities/health_record_file.dart';

/// Field-level validation errors for health record text fields.
enum HealthRecordTextError { required, tooLong }

/// Field-level validation errors for a picked document file.
enum HealthRecordFileError {
  required,
  empty,
  invalidName,
  unsupportedType,
  tooLarge,
}

/// A document selected by the user, before it is uploaded.
class PickedHealthDocument {
  const PickedHealthDocument({
    required this.originalName,
    required this.contentType,
    required this.bytes,
  });

  final String originalName;
  final String contentType;
  final Uint8List bytes;

  int get sizeBytes => bytes.length;
}

/// Values saved when a health record with one document is created.
class HealthRecordDraft {
  const HealthRecordDraft({
    required this.recipientId,
    required this.title,
    required this.category,
    this.appointmentId,
    this.recordDate,
    this.notes,
  });

  final String recipientId;
  final String? appointmentId;
  final String title;
  final HealthRecordCategory category;
  final DateTime? recordDate;
  final String? notes;
}

/// Pure validation rules shared by the upload UI and repository.
abstract final class HealthRecordRules {
  static const int maxFileSizeBytes = 10 * 1024 * 1024;
  static const int maxTitleLength = 255;
  static const int maxNotesLength = 1000;
  static const int maxOriginalNameLength = 255;
  static const int maxFilesPerRecord = 5;
  static const int maxUploadTimestampSkewSeconds = 600;
  static const int maxIdLength = 128;

  static final RegExp _validId = RegExp(r'^[A-Za-z0-9_-]{1,128}$');

  static bool isValidId(String value) => _validId.hasMatch(value);

  static bool isAllowedContentType(String value) =>
      HealthDocumentContentTypes.allowed.contains(value);

  static String normalizeOriginalName(String raw) {
    final normalized = raw.replaceAll('\\', '/');
    final segments = normalized.split('/');
    return segments.isEmpty ? '' : segments.last.trim();
  }

  static String? normalizeOptional(String? raw) {
    final value = raw?.trim();
    if (value == null || value.isEmpty) {
      return null;
    }
    return value;
  }

  static HealthRecordTextError? validateTitle(String? raw) {
    final value = raw?.trim() ?? '';
    if (value.isEmpty) {
      return HealthRecordTextError.required;
    }
    if (value.length > maxTitleLength) {
      return HealthRecordTextError.tooLong;
    }
    return null;
  }

  static HealthRecordTextError? validateNotes(String? raw) {
    final value = raw?.trim() ?? '';
    if (value.length > maxNotesLength) {
      return HealthRecordTextError.tooLong;
    }
    return null;
  }

  static HealthRecordFileError? validateDocument(
    PickedHealthDocument? document,
  ) {
    if (document == null) {
      return HealthRecordFileError.required;
    }
    if (document.bytes.isEmpty) {
      return HealthRecordFileError.empty;
    }
    final name = normalizeOriginalName(document.originalName);
    if (name.isEmpty || name.length > maxOriginalNameLength) {
      return HealthRecordFileError.invalidName;
    }
    if (!isAllowedContentType(document.contentType)) {
      return HealthRecordFileError.unsupportedType;
    }
    if (document.bytes.length > maxFileSizeBytes) {
      return HealthRecordFileError.tooLarge;
    }
    return null;
  }

  static String storagePath({required String spaceId, required String fileId}) {
    return 'spaces/$spaceId/files/$fileId';
  }
}
