import 'dart:async';
import 'dart:typed_data';

import 'package:app_medicament/features/documents/domain/entities/health_record.dart';
import 'package:app_medicament/features/documents/domain/repositories/document_file_picker.dart';
import 'package:app_medicament/features/documents/domain/repositories/health_document_platform.dart';
import 'package:app_medicament/features/documents/domain/repositories/health_record_repository.dart';
import 'package:app_medicament/features/documents/domain/value_objects/health_record_draft.dart';

class FakeHealthRecordRepository implements HealthRecordRepository {
  final StreamController<HealthRecordsResult> _controller =
      StreamController<HealthRecordsResult>.broadcast();

  HealthRecordsResult recordsResult = const HealthRecordsLoaded(
    <HealthRecord>[],
  );
  Completer<void>? recordsGate;
  int watchCalls = 0;
  String? lastWatchSpaceId;

  int createCalls = 0;
  String? lastCreateSpaceId;
  String? lastCreateCreatedByUid;
  HealthRecordDraft? lastCreateDraft;
  PickedHealthDocument? lastCreateDocument;
  HealthRecordFailureCode? createFailureCode;
  Completer<void>? createPending;

  int deleteCalls = 0;
  String? lastDeleteSpaceId;
  HealthRecord? lastDeletedRecord;
  HealthRecordFailureCode? deleteFailureCode;
  Completer<void>? deletePending;

  int readCalls = 0;
  String? lastReadStoragePath;
  HealthFileReadResult readResult = HealthFileReadLoaded(
    Uint8List.fromList(const [0x25, 0x50, 0x44, 0x46]),
  );
  Completer<void>? readPending;

  void emitRecords(HealthRecordsResult result) {
    recordsResult = result;
    _controller.add(result);
  }

  Future<void> dispose() async {
    await _controller.close();
  }

  @override
  Stream<HealthRecordsResult> watchHealthRecords({required String spaceId}) {
    watchCalls++;
    lastWatchSpaceId = spaceId;
    return _watchStream();
  }

  Stream<HealthRecordsResult> _watchStream() async* {
    final gate = recordsGate;
    if (gate != null) {
      await gate.future;
    }
    yield recordsResult;
    yield* _controller.stream;
  }

  @override
  Future<HealthRecordMutationResult> createDocument({
    required String spaceId,
    required String createdByUid,
    required HealthRecordDraft draft,
    required PickedHealthDocument document,
  }) async {
    createCalls++;
    lastCreateSpaceId = spaceId;
    lastCreateCreatedByUid = createdByUid;
    lastCreateDraft = draft;
    lastCreateDocument = document;
    final pending = createPending;
    if (pending != null) {
      await pending.future;
    }
    final failure = createFailureCode;
    if (failure != null) {
      return HealthRecordMutationFailed(failure);
    }
    return const HealthRecordMutationSuccess();
  }

  @override
  Future<HealthRecordMutationResult> deleteRecord({
    required String spaceId,
    required HealthRecord record,
  }) async {
    deleteCalls++;
    lastDeleteSpaceId = spaceId;
    lastDeletedRecord = record;
    final pending = deletePending;
    if (pending != null) {
      await pending.future;
    }
    final failure = deleteFailureCode;
    if (failure != null) {
      return HealthRecordMutationFailed(failure);
    }
    return const HealthRecordMutationSuccess();
  }

  @override
  Future<HealthFileReadResult> readFile({required String storagePath}) async {
    readCalls++;
    lastReadStoragePath = storagePath;
    final pending = readPending;
    if (pending != null) {
      await pending.future;
    }
    return readResult;
  }
}

class FakeDocumentFilePicker implements DocumentFilePicker {
  DocumentPickResult result = const DocumentPickCancelled();
  int pickCalls = 0;

  @override
  Future<DocumentPickResult> pickDocument() async {
    pickCalls++;
    return result;
  }
}

class FakeHealthDocumentPlatform implements HealthDocumentPlatform {
  HealthDocumentActionResult openResult = const HealthDocumentActionSuccess();
  HealthDocumentActionResult saveResult = const HealthDocumentActionSuccess();

  int openCalls = 0;
  String? lastOpenedName;
  String? lastOpenedContentType;
  Uint8List? lastOpenedBytes;

  int saveCalls = 0;
  String? lastSavedName;
  String? lastSavedContentType;
  Uint8List? lastSavedBytes;

  int clearTemporaryFilesCalls = 0;

  @override
  Future<HealthDocumentActionResult> openDocument({
    required String originalName,
    required String contentType,
    required Uint8List bytes,
  }) async {
    openCalls++;
    lastOpenedName = originalName;
    lastOpenedContentType = contentType;
    lastOpenedBytes = bytes;
    return openResult;
  }

  @override
  Future<HealthDocumentActionResult> saveDocument({
    required String originalName,
    required String contentType,
    required Uint8List bytes,
  }) async {
    saveCalls++;
    lastSavedName = originalName;
    lastSavedContentType = contentType;
    lastSavedBytes = bytes;
    return saveResult;
  }

  @override
  Future<void> clearTemporaryFiles() async {
    clearTemporaryFilesCalls++;
  }
}

