import 'dart:developer' as developer;
import 'dart:typed_data';

import 'package:app_medicament/features/documents/domain/entities/health_record.dart';
import 'package:app_medicament/features/documents/domain/entities/health_record_file.dart';
import 'package:app_medicament/features/documents/domain/repositories/health_record_repository.dart';
import 'package:app_medicament/features/documents/domain/value_objects/health_record_draft.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

typedef HealthRecordDocument = ({String id, Map<String, Object?> data});

typedef WatchHealthRecordsHandler = Stream<List<HealthRecordDocument>> Function(
  String spaceId,
);
typedef AllocateHealthRecordIdHandler = String Function(String spaceId);
typedef UploadHealthFileHandler = Future<void> Function(
  String storagePath,
  Uint8List bytes,
  String contentType,
);
typedef DeleteHealthFileHandler = Future<void> Function(String storagePath);
typedef ReadHealthFileHandler = Future<Uint8List?> Function(
  String storagePath,
  int maxSizeBytes,
);
typedef CreateHealthRecordHandler = Future<void> Function(
  String spaceId,
  String recordId,
  Map<String, Object?> payload,
);
typedef DeleteHealthRecordHandler = Future<void> Function(
  String spaceId,
  String recordId,
);

/// Health records stored in Firestore and private files stored in Cloud
/// Storage. File bytes are always read through the authenticated SDK; download
/// URLs are never used.
class FirebaseHealthRecordRepository implements HealthRecordRepository {
  FirebaseHealthRecordRepository(
    FirebaseFirestore firestore,
    FirebaseStorage storage, {
    DateTime Function()? now,
  }) : this.withHandlers(
         watchHealthRecords: (spaceId) {
           return firestore
               .collection('spaces')
               .doc(spaceId)
               .collection('healthRecords')
               .orderBy('createdAt', descending: true)
               .limit(100)
               .snapshots()
               .map(
                 (snapshot) => [
                   for (final document in snapshot.docs)
                     (
                       id: document.id,
                       data: Map<String, Object?>.from(document.data()),
                     ),
                 ],
               );
         },
         allocateId: (spaceId) {
           return firestore
               .collection('spaces')
               .doc(spaceId)
               .collection('healthRecords')
               .doc()
               .id;
         },
         uploadFile: (storagePath, bytes, contentType) async {
           await storage
               .ref(storagePath)
               .putData(bytes, SettableMetadata(contentType: contentType));
         },
         deleteFile: (storagePath) async {
           await storage.ref(storagePath).delete();
         },
         readFile: (storagePath, maxSizeBytes) {
           return storage.ref(storagePath).getData(maxSizeBytes);
         },
         createRecord: (spaceId, recordId, payload) async {
           await firestore
               .collection('spaces')
               .doc(spaceId)
               .collection('healthRecords')
               .doc(recordId)
               .set(payload);
         },
         deleteRecord: (spaceId, recordId) async {
           await firestore
               .collection('spaces')
               .doc(spaceId)
               .collection('healthRecords')
               .doc(recordId)
               .delete();
         },
         now: now ?? DateTime.now,
       );

  FirebaseHealthRecordRepository.withHandlers({
    required this._watchHealthRecords,
    required this._allocateId,
    required this._uploadFile,
    required this._deleteFile,
    required this._readFile,
    required this._createRecord,
    required this._deleteRecord,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final WatchHealthRecordsHandler _watchHealthRecords;
  final AllocateHealthRecordIdHandler _allocateId;
  final UploadHealthFileHandler _uploadFile;
  final DeleteHealthFileHandler _deleteFile;
  final ReadHealthFileHandler _readFile;
  final CreateHealthRecordHandler _createRecord;
  final DeleteHealthRecordHandler _deleteRecord;
  final DateTime Function() _now;

  static final RegExp _storagePathPattern = RegExp(
    r'^spaces/([A-Za-z0-9_-]{1,128})/files/([A-Za-z0-9_-]{1,128})$',
  );

  @override
  Stream<HealthRecordsResult> watchHealthRecords({
    required String spaceId,
  }) async* {
    try {
      await for (final documents in _watchHealthRecords(spaceId)) {
        final records = <HealthRecord>[];
        var valid = true;
        for (final document in documents) {
          final record = _healthRecordFrom(document);
          if (record == null) {
            valid = false;
            break;
          }
          records.add(record);
        }
        if (!valid) {
          yield const HealthRecordsFailed(HealthRecordFailureCode.invalidData);
          continue;
        }
        records.sort(_compareHealthRecords);
        yield HealthRecordsLoaded(List<HealthRecord>.unmodifiable(records));
      }
    } on FirebaseException catch (error) {
      yield HealthRecordsFailed(_firestoreFailureCode(error.code));
    } on Object {
      yield const HealthRecordsFailed(HealthRecordFailureCode.unknown);
    }
  }

  @override
  Future<HealthRecordMutationResult> createDocument({
    required String spaceId,
    required String createdByUid,
    required HealthRecordDraft draft,
    required PickedHealthDocument document,
  }) async {
    final hasValidFields =
        HealthRecordRules.isValidId(spaceId) &&
        HealthRecordRules.isValidId(createdByUid) &&
        HealthRecordRules.isValidId(draft.recipientId) &&
        (draft.appointmentId == null ||
            HealthRecordRules.isValidId(draft.appointmentId!)) &&
        HealthRecordRules.validateTitle(draft.title) == null &&
        HealthRecordRules.validateNotes(draft.notes) == null;
    if (!hasValidFields) {
      return const HealthRecordMutationFailed(
        HealthRecordFailureCode.invalidInput,
      );
    }
    if (HealthRecordRules.validateDocument(document) != null) {
      return const HealthRecordMutationFailed(
        HealthRecordFailureCode.invalidFile,
      );
    }

    final recordId = _allocateId(spaceId);
    if (!HealthRecordRules.isValidId(recordId)) {
      return const HealthRecordMutationFailed(
        HealthRecordFailureCode.invalidData,
      );
    }
    final fileId = recordId;
    final storagePath = HealthRecordRules.storagePath(
      spaceId: spaceId,
      fileId: fileId,
    );
    final originalName = HealthRecordRules.normalizeOriginalName(
      document.originalName,
    );
    final recordDate = draft.recordDate;
    final appointmentId = draft.appointmentId;
    final notes = HealthRecordRules.normalizeOptional(draft.notes);
    final payload = <String, Object?>{
      'recipientId': draft.recipientId,
      'appointmentId': ?appointmentId,
      'title': draft.title.trim(),
      'category': draft.category.wireValue,
      'recordDate': ?(recordDate == null
          ? null
          : Timestamp.fromDate(recordDate.toUtc())),
      'notes': ?notes,
      'files': <Map<String, Object?>>[
        <String, Object?>{
          'fileId': fileId,
          'storagePath': storagePath,
          'originalName': originalName,
          'contentType': document.contentType,
          'sizeBytes': document.sizeBytes,
          'uploadedByUid': createdByUid,
          'uploadedAt': Timestamp.fromDate(_now().toUtc()),
        },
      ],
      'createdByUid': createdByUid,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };

    try {
      await _uploadFile(storagePath, document.bytes, document.contentType);
    } on FirebaseException catch (error) {
      return HealthRecordMutationFailed(_storageFailureCode(error.code));
    } on Object {
      return const HealthRecordMutationFailed(HealthRecordFailureCode.unknown);
    }

    try {
      await _createRecord(spaceId, recordId, payload);
      return const HealthRecordMutationSuccess();
    } on FirebaseException catch (error) {
      await _cleanupUploadedFile(storagePath);
      return HealthRecordMutationFailed(_firestoreFailureCode(error.code));
    } on Object {
      await _cleanupUploadedFile(storagePath);
      return const HealthRecordMutationFailed(HealthRecordFailureCode.unknown);
    }
  }

  @override
  Future<HealthRecordMutationResult> deleteRecord({
    required String spaceId,
    required HealthRecord record,
  }) async {
    if (!HealthRecordRules.isValidId(spaceId) ||
        !HealthRecordRules.isValidId(record.id)) {
      return const HealthRecordMutationFailed(
        HealthRecordFailureCode.invalidInput,
      );
    }
    try {
      await _deleteRecord(spaceId, record.id);
    } on FirebaseException catch (error) {
      return HealthRecordMutationFailed(_firestoreFailureCode(error.code));
    } on Object {
      return const HealthRecordMutationFailed(HealthRecordFailureCode.unknown);
    }

    for (final file in record.files) {
      try {
        await _deleteFile(file.storagePath);
      } on Object {
        // The record is already gone. Log without file names, paths, or
        // personal data; orphan cleanup is tracked for Task 18.
        developer.log(
          'Failed to delete a health document file after its record was removed.',
          name: 'HealthRecordRepository',
        );
      }
    }
    return const HealthRecordMutationSuccess();
  }

  @override
  Future<HealthFileReadResult> readFile({required String storagePath}) async {
    try {
      final bytes = await _readFile(
        storagePath,
        HealthRecordRules.maxFileSizeBytes,
      );
      if (bytes == null) {
        return const HealthFileReadFailed(HealthRecordFailureCode.notFound);
      }
      return HealthFileReadLoaded(bytes);
    } on FirebaseException catch (error) {
      return HealthFileReadFailed(_storageFailureCode(error.code));
    } on Object {
      return const HealthFileReadFailed(HealthRecordFailureCode.unknown);
    }
  }

  Future<void> _cleanupUploadedFile(String storagePath) async {
    try {
      await _deleteFile(storagePath);
    } on Object {
      // Do not log the path or file name. Orphan cleanup is tracked for
      // Task 18.
      developer.log(
        'Failed to delete an uploaded health document after a record write failure.',
        name: 'HealthRecordRepository',
      );
    }
  }

  int _compareHealthRecords(HealthRecord a, HealthRecord b) {
    final aCreated = a.createdAt;
    final bCreated = b.createdAt;
    if (aCreated != null && bCreated != null) {
      final createdCompare = bCreated.compareTo(aCreated);
      if (createdCompare != 0) {
        return createdCompare;
      }
    } else if (aCreated != null) {
      return -1;
    } else if (bCreated != null) {
      return 1;
    }
    return a.id.compareTo(b.id);
  }

  HealthRecord? _healthRecordFrom(HealthRecordDocument document) {
    final data = document.data;
    final recipientId = _requiredText(data['recipientId'], 128);
    final title = _requiredText(
      data['title'],
      HealthRecordRules.maxTitleLength,
    );
    final category = HealthRecordCategory.fromWireValue(data['category']);
    final createdByUid = _requiredId(data['createdByUid']);
    final files = _healthFiles(data['files']);
    if (recipientId == null ||
        title == null ||
        category == null ||
        createdByUid == null ||
        files == null) {
      return null;
    }

    final appointmentId = _optionalId(data['appointmentId']);
    if (appointmentId.invalid) {
      return null;
    }
    final notes = _optionalText(
      data['notes'],
      HealthRecordRules.maxNotesLength,
    );
    if (notes.invalid) {
      return null;
    }
    final recordDate = _optionalDate(data['recordDate']);
    final createdAt = _optionalDate(data['createdAt']);
    final updatedAt = _optionalDate(data['updatedAt']);
    if (recordDate.invalid || createdAt.invalid || updatedAt.invalid) {
      return null;
    }

    return HealthRecord(
      id: document.id,
      recipientId: recipientId,
      appointmentId: appointmentId.value,
      title: title,
      category: category,
      recordDate: recordDate.value,
      notes: notes.value,
      files: files,
      createdByUid: createdByUid,
      createdAt: createdAt.value,
      updatedAt: updatedAt.value,
    );
  }

  List<HealthRecordFile>? _healthFiles(Object? raw) {
    if (raw is! List ||
        raw.isEmpty ||
        raw.length > HealthRecordRules.maxFilesPerRecord) {
      return null;
    }
    final files = <HealthRecordFile>[];
    for (final item in raw) {
      if (item is! Map) {
        return null;
      }
      final data = <String, Object?>{};
      for (final entry in item.entries) {
        final key = entry.key;
        if (key is! String) {
          return null;
        }
        data[key] = entry.value;
      }
      final file = _healthFileFrom(data);
      if (file == null) {
        return null;
      }
      files.add(file);
    }
    return List<HealthRecordFile>.unmodifiable(files);
  }

  HealthRecordFile? _healthFileFrom(Map<String, Object?> data) {
    final fileId = _requiredId(data['fileId']);
    final storagePath = data['storagePath'];
    final originalName = _requiredText(
      data['originalName'],
      HealthRecordRules.maxOriginalNameLength,
    );
    final contentType = data['contentType'];
    final sizeBytes = data['sizeBytes'];
    final uploadedByUid = _requiredId(data['uploadedByUid']);
    final uploadedAt = _optionalDate(data['uploadedAt']);
    if (fileId == null ||
        storagePath is! String ||
        originalName == null ||
        contentType is! String ||
        !HealthRecordRules.isAllowedContentType(contentType) ||
        sizeBytes is! int ||
        sizeBytes <= 0 ||
        sizeBytes > HealthRecordRules.maxFileSizeBytes ||
        uploadedByUid == null ||
        uploadedAt.invalid ||
        uploadedAt.value == null) {
      return null;
    }
    final match = _storagePathPattern.firstMatch(storagePath);
    if (match == null || match.group(2) != fileId) {
      return null;
    }
    return HealthRecordFile(
      fileId: fileId,
      storagePath: storagePath,
      originalName: originalName,
      contentType: contentType,
      sizeBytes: sizeBytes,
      uploadedByUid: uploadedByUid,
      uploadedAt: uploadedAt.value!,
    );
  }

  String? _requiredText(Object? raw, int maxLength) {
    if (raw is! String) {
      return null;
    }
    final value = raw.trim();
    if (value.isEmpty || value.length > maxLength) {
      return null;
    }
    return value;
  }

  String? _requiredId(Object? raw) {
    if (raw is! String) {
      return null;
    }
    final value = raw.trim();
    if (!HealthRecordRules.isValidId(value)) {
      return null;
    }
    return value;
  }

  ({String? value, bool invalid}) _optionalId(Object? raw) {
    if (raw == null) {
      return (value: null, invalid: false);
    }
    if (raw is! String) {
      return (value: null, invalid: true);
    }
    final value = raw.trim();
    if (!HealthRecordRules.isValidId(value)) {
      return (value: null, invalid: true);
    }
    return (value: value, invalid: false);
  }

  ({String? value, bool invalid}) _optionalText(Object? raw, int maxLength) {
    if (raw == null) {
      return (value: null, invalid: false);
    }
    if (raw is! String) {
      return (value: null, invalid: true);
    }
    final value = raw.trim();
    if (value.isEmpty || value.length > maxLength) {
      return (value: null, invalid: true);
    }
    return (value: value, invalid: false);
  }

  ({DateTime? value, bool invalid}) _optionalDate(Object? raw) {
    if (raw == null) {
      return (value: null, invalid: false);
    }
    if (raw is Timestamp) {
      return (value: raw.toDate().toUtc(), invalid: false);
    }
    if (raw is DateTime) {
      return (value: raw.toUtc(), invalid: false);
    }
    return (value: null, invalid: true);
  }

  HealthRecordFailureCode _firestoreFailureCode(String code) {
    return switch (code) {
      'permission-denied' => HealthRecordFailureCode.permissionDenied,
      'unauthenticated' => HealthRecordFailureCode.unauthenticated,
      'invalid-argument' => HealthRecordFailureCode.invalidInput,
      'not-found' => HealthRecordFailureCode.notFound,
      'unavailable' ||
      'deadline-exceeded' => HealthRecordFailureCode.unavailable,
      _ => HealthRecordFailureCode.unknown,
    };
  }

  HealthRecordFailureCode _storageFailureCode(String code) {
    return switch (code) {
      'unauthorized' ||
      'permission-denied' => HealthRecordFailureCode.permissionDenied,
      'unauthenticated' => HealthRecordFailureCode.unauthenticated,
      'invalid-argument' => HealthRecordFailureCode.invalidInput,
      'object-not-found' || 'not-found' => HealthRecordFailureCode.notFound,
      'unavailable' ||
      'deadline-exceeded' ||
      'retry-limit-exceeded' => HealthRecordFailureCode.unavailable,
      _ => HealthRecordFailureCode.unknown,
    };
  }
}
