import 'package:freezed_annotation/freezed_annotation.dart';

part 'health_record_file.freezed.dart';

abstract final class HealthDocumentContentTypes {
  static const String pdf = 'application/pdf';
  static const String jpeg = 'image/jpeg';
  static const String png = 'image/png';

  static const List<String> allowed = [pdf, jpeg, png];
}

/// Metadata for one stored health document file entry.
@freezed
abstract class HealthRecordFile with _$HealthRecordFile {
  const factory HealthRecordFile({
    required String fileId,
    required String storagePath,
    required String originalName,
    required String contentType,
    required int sizeBytes,
    required String uploadedByUid,
    required DateTime uploadedAt,
  }) = _HealthRecordFile;

  const HealthRecordFile._();

  bool get isImage =>
      contentType == HealthDocumentContentTypes.jpeg ||
      contentType == HealthDocumentContentTypes.png;

  bool get isPdf => contentType == HealthDocumentContentTypes.pdf;
}
