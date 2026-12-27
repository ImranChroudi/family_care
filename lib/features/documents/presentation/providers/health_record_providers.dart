import 'dart:typed_data';

import 'package:app_medicament/core/session/session_providers.dart';
import 'package:app_medicament/features/documents/domain/entities/health_record.dart';
import 'package:app_medicament/features/documents/domain/entities/health_record_file.dart';
import 'package:app_medicament/features/documents/domain/repositories/health_document_platform.dart';
import 'package:app_medicament/features/documents/domain/repositories/health_record_repository.dart';
import 'package:app_medicament/features/documents/domain/value_objects/health_record_draft.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef AppointmentDocumentsQuery = ({String spaceId, String appointmentId});

final healthRecordsProvider = StreamProvider.autoDispose
    .family<HealthRecordsResult, String>((ref, spaceId) {
      return ref
          .watch(healthRecordRepositoryProvider)
          .watchHealthRecords(spaceId: spaceId);
    });

final appointmentDocumentsProvider = Provider.autoDispose
    .family<AsyncValue<HealthRecordsResult>, AppointmentDocumentsQuery>((
      ref,
      query,
    ) {
      final async = ref.watch(healthRecordsProvider(query.spaceId));
      return async.whenData(
        (result) => switch (result) {
          HealthRecordsLoaded(:final records) => HealthRecordsLoaded(
            List<HealthRecord>.unmodifiable(
              records.where(
                (record) => record.appointmentId == query.appointmentId,
              ),
            ),
          ),
          HealthRecordsFailed() => result,
        },
      );
    });

class HealthDocumentUploadState {
  const HealthDocumentUploadState({this.isUploading = false, this.failureCode});

  final bool isUploading;
  final HealthRecordFailureCode? failureCode;
}

final healthDocumentUploadControllerProvider =
    NotifierProvider.autoDispose<
      HealthDocumentUploadController,
      HealthDocumentUploadState
    >(HealthDocumentUploadController.new);

class HealthDocumentUploadController
    extends Notifier<HealthDocumentUploadState> {
  @override
  HealthDocumentUploadState build() => const HealthDocumentUploadState();

  /// Uploads one document and creates its health record. The controller guards
  /// double taps; the repository uploads the file before creating the record.
  Future<bool> upload({
    required String spaceId,
    required String createdByUid,
    required HealthRecordDraft draft,
    required PickedHealthDocument document,
  }) async {
    if (state.isUploading) {
      return false;
    }
    if (HealthRecordRules.validateDocument(document) != null) {
      state = const HealthDocumentUploadState(
        failureCode: HealthRecordFailureCode.invalidFile,
      );
      return false;
    }
    if (HealthRecordRules.validateTitle(draft.title) != null ||
        HealthRecordRules.validateNotes(draft.notes) != null ||
        !HealthRecordRules.isValidId(draft.recipientId) ||
        (draft.appointmentId != null &&
            !HealthRecordRules.isValidId(draft.appointmentId!))) {
      state = const HealthDocumentUploadState(
        failureCode: HealthRecordFailureCode.invalidInput,
      );
      return false;
    }

    state = const HealthDocumentUploadState(isUploading: true);
    final result = await ref
        .read(healthRecordRepositoryProvider)
        .createDocument(
          spaceId: spaceId,
          createdByUid: createdByUid,
          draft: draft,
          document: document,
        );
    if (!ref.mounted) {
      return false;
    }
    switch (result) {
      case HealthRecordMutationSuccess():
        state = const HealthDocumentUploadState();
        return true;
      case HealthRecordMutationFailed(:final code):
        state = HealthDocumentUploadState(failureCode: code);
        return false;
    }
  }

  void clearFailure() {
    if (state.isUploading) {
      return;
    }
    state = const HealthDocumentUploadState();
  }
}

class HealthRecordDeleteState {
  const HealthRecordDeleteState({this.deletingRecordId, this.failureCode});

  final String? deletingRecordId;
  final HealthRecordFailureCode? failureCode;

  bool isDeleting(String recordId) => deletingRecordId == recordId;
}

final healthRecordDeleteControllerProvider =
    NotifierProvider.autoDispose<
      HealthRecordDeleteController,
      HealthRecordDeleteState
    >(HealthRecordDeleteController.new);

class HealthRecordDeleteController extends Notifier<HealthRecordDeleteState> {
  @override
  HealthRecordDeleteState build() => const HealthRecordDeleteState();

  Future<bool> deleteRecord({
    required String spaceId,
    required HealthRecord record,
  }) async {
    if (state.deletingRecordId != null) {
      return false;
    }
    state = HealthRecordDeleteState(deletingRecordId: record.id);
    final result = await ref
        .read(healthRecordRepositoryProvider)
        .deleteRecord(spaceId: spaceId, record: record);
    if (!ref.mounted) {
      return false;
    }
    switch (result) {
      case HealthRecordMutationSuccess():
        state = const HealthRecordDeleteState();
        return true;
      case HealthRecordMutationFailed(:final code):
        state = HealthRecordDeleteState(failureCode: code);
        return false;
    }
  }

  void clearFailure() {
    if (state.deletingRecordId != null) {
      return;
    }
    state = const HealthRecordDeleteState();
  }
}

enum HealthDocumentActionKind { open, save }

class HealthDocumentActionsState {
  const HealthDocumentActionsState({
    this.busyRecordId,
    this.busyKind,
    this.failureCode,
  });

  final String? busyRecordId;
  final HealthDocumentActionKind? busyKind;
  final HealthRecordFailureCode? failureCode;

  bool isBusy(String recordId) => busyRecordId == recordId;

  bool isBusyWith(String recordId, HealthDocumentActionKind kind) =>
      busyRecordId == recordId && busyKind == kind;
}

class HealthRecordImagePreview {
  const HealthRecordImagePreview({
    required this.record,
    required this.file,
    required this.bytes,
  });

  final HealthRecord record;
  final HealthRecordFile file;
  final Uint8List bytes;
}

final healthDocumentActionsControllerProvider =
    NotifierProvider.autoDispose<
      HealthDocumentActionsController,
      HealthDocumentActionsState
    >(HealthDocumentActionsController.new);

class HealthDocumentActionsController
    extends Notifier<HealthDocumentActionsState> {
  @override
  HealthDocumentActionsState build() => const HealthDocumentActionsState();

  /// Reads the file through the authenticated SDK. Images are returned as
  /// in-memory bytes for an in-app preview; PDFs are opened by the platform
  /// action (app-private temporary file, deleted after use).
  Future<HealthRecordImagePreview?> openRecord(HealthRecord record) async {
    if (state.busyRecordId != null) {
      return null;
    }
    final file = record.primaryFile;
    if (file == null) {
      state = const HealthDocumentActionsState(
        failureCode: HealthRecordFailureCode.invalidFile,
      );
      return null;
    }
    state = HealthDocumentActionsState(
      busyRecordId: record.id,
      busyKind: HealthDocumentActionKind.open,
    );
    final read = await ref
        .read(healthRecordRepositoryProvider)
        .readFile(storagePath: file.storagePath);
    if (!ref.mounted) {
      return null;
    }
    switch (read) {
      case HealthFileReadFailed(:final code):
        state = HealthDocumentActionsState(failureCode: code);
        return null;
      case HealthFileReadLoaded(:final bytes):
        if (file.isImage) {
          state = const HealthDocumentActionsState();
          return HealthRecordImagePreview(
            record: record,
            file: file,
            bytes: bytes,
          );
        }
        final platform = ref.read(healthDocumentPlatformProvider);
        final result = await platform.openDocument(
          originalName: file.originalName,
          contentType: file.contentType,
          bytes: bytes,
        );
        if (!ref.mounted) {
          return null;
        }
        state = _stateForPlatformResult(result);
        return null;
    }
  }

  Future<bool> saveRecord(HealthRecord record) async {
    if (state.busyRecordId != null) {
      return false;
    }
    final file = record.primaryFile;
    if (file == null) {
      state = const HealthDocumentActionsState(
        failureCode: HealthRecordFailureCode.invalidFile,
      );
      return false;
    }
    state = HealthDocumentActionsState(
      busyRecordId: record.id,
      busyKind: HealthDocumentActionKind.save,
    );
    final read = await ref
        .read(healthRecordRepositoryProvider)
        .readFile(storagePath: file.storagePath);
    if (!ref.mounted) {
      return false;
    }
    switch (read) {
      case HealthFileReadFailed(:final code):
        state = HealthDocumentActionsState(failureCode: code);
        return false;
      case HealthFileReadLoaded(:final bytes):
        final platform = ref.read(healthDocumentPlatformProvider);
        final result = await platform.saveDocument(
          originalName: file.originalName,
          contentType: file.contentType,
          bytes: bytes,
        );
        if (!ref.mounted) {
          return false;
        }
        switch (result) {
          case HealthDocumentActionSuccess():
            state = const HealthDocumentActionsState();
            return true;
          case HealthDocumentActionFailed(:final failure):
            if (failure == HealthDocumentActionFailure.cancelled) {
              state = const HealthDocumentActionsState();
              return false;
            }
            state = HealthDocumentActionsState(
              failureCode: failure == HealthDocumentActionFailure.unavailable
                  ? HealthRecordFailureCode.unavailable
                  : HealthRecordFailureCode.unknown,
            );
            return false;
        }
    }
  }

  void clearFailure() {
    if (state.busyRecordId != null) {
      return;
    }
    state = const HealthDocumentActionsState();
  }

  HealthDocumentActionsState _stateForPlatformResult(
    HealthDocumentActionResult result,
  ) {
    return switch (result) {
      HealthDocumentActionSuccess() => const HealthDocumentActionsState(),
      HealthDocumentActionFailed(
        failure: HealthDocumentActionFailure.cancelled,
      ) =>
        const HealthDocumentActionsState(),
      HealthDocumentActionFailed(
        failure: HealthDocumentActionFailure.unavailable,
      ) =>
        const HealthDocumentActionsState(
          failureCode: HealthRecordFailureCode.unavailable,
        ),
      HealthDocumentActionFailed() => const HealthDocumentActionsState(
        failureCode: HealthRecordFailureCode.unknown,
      ),
    };
  }
}
