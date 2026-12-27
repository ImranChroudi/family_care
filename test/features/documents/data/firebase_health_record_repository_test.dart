import 'dart:typed_data';

import 'package:app_medicament/features/documents/data/firebase_health_record_repository.dart';
import 'package:app_medicament/features/documents/domain/entities/health_record.dart';
import 'package:app_medicament/features/documents/domain/entities/health_record_file.dart';
import 'package:app_medicament/features/documents/domain/repositories/health_record_repository.dart';
import 'package:app_medicament/features/documents/domain/value_objects/health_record_draft.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, Object?> _rawRecord({
  String spaceId = 'space-1',
  String fileId = 'rec-1',
  String title = 'Visit summary',
  String category = 'doctor_note',
  String? appointmentId = 'appt-1',
  DateTime? createdAt,
}) {
  final uploadedAt = DateTime.utc(2026, 1, 2, 10, 30);
  return {
    'recipientId': 'recipient-1',
    'appointmentId': appointmentId,
    'title': title,
    'category': category,
    'files': [
      {
        'fileId': fileId,
        'storagePath': 'spaces/$spaceId/files/$fileId',
        'originalName': 'summary.pdf',
        'contentType': HealthDocumentContentTypes.pdf,
        'sizeBytes': 128,
        'uploadedByUid': 'user-1',
        'uploadedAt': Timestamp.fromDate(uploadedAt),
      },
    ],
    'createdByUid': 'user-1',
    'createdAt': Timestamp.fromDate(createdAt ?? uploadedAt),
    'updatedAt': Timestamp.fromDate(createdAt ?? uploadedAt),
  };
}

PickedHealthDocument _pickedPdf() {
  return PickedHealthDocument(
    originalName: '/tmp/summary.pdf',
    contentType: HealthDocumentContentTypes.pdf,
    bytes: Uint8List.fromList(const [0x25, 0x50, 0x44, 0x46]),
  );
}

void main() {
  group('FirebaseHealthRecordRepository', () {
    test('uploads file first then writes health record payload', () async {
      final events = <String>[];
      String? uploadedPath;
      String? uploadedType;
      Map<String, Object?>? createdPayload;
      final fixedNow = DateTime.utc(2026, 2, 1, 12, 0);

      final repository = FirebaseHealthRecordRepository.withHandlers(
        watchHealthRecords: (_) => const Stream.empty(),
        allocateId: (_) => 'rec-100',
        uploadFile: (path, bytes, contentType) async {
          events.add('upload');
          uploadedPath = path;
          uploadedType = contentType;
        },
        deleteFile: (_) async => events.add('deleteFile'),
        readFile: (_, _) async => Uint8List(0),
        createRecord: (spaceId, recordId, payload) async {
          events.add('createRecord');
          createdPayload = payload;
        },
        deleteRecord: (_, _) async {},
        now: () => fixedNow,
      );

      final result = await repository.createDocument(
        spaceId: 'space-1',
        createdByUid: 'user-1',
        draft: HealthRecordDraft(
          recipientId: 'recipient-1',
          appointmentId: 'appt-1',
          title: '  Lab summary  ',
          category: HealthRecordCategory.doctorNote,
          recordDate: DateTime.utc(2026, 1, 30),
        ),
        document: _pickedPdf(),
      );

      expect(result, isA<HealthRecordMutationSuccess>());
      expect(events, ['upload', 'createRecord']);
      expect(uploadedPath, 'spaces/space-1/files/rec-100');
      expect(uploadedType, HealthDocumentContentTypes.pdf);
      expect(createdPayload?['title'], 'Lab summary');
      expect(createdPayload?['category'], 'doctor_note');
      expect(createdPayload?['appointmentId'], 'appt-1');
      final files = createdPayload?['files'] as List<Map<String, Object?>>?;
      expect(files, hasLength(1));
      expect(files?.first['originalName'], 'summary.pdf');
      expect(files?.first['storagePath'], 'spaces/space-1/files/rec-100');
      expect(files?.first['uploadedByUid'], 'user-1');
    });

    test('deletes uploaded file when Firestore record write fails', () async {
      final events = <String>[];
      String? cleanedPath;

      final repository = FirebaseHealthRecordRepository.withHandlers(
        watchHealthRecords: (_) => const Stream.empty(),
        allocateId: (_) => 'rec-200',
        uploadFile: (path, bytes, contentType) async => events.add('upload'),
        deleteFile: (path) async {
          events.add('cleanup');
          cleanedPath = path;
        },
        readFile: (_, _) async => Uint8List(0),
        createRecord: (_, _, _) async {
          events.add('createRecord');
          throw FirebaseException(
            plugin: 'cloud_firestore',
            code: 'permission-denied',
          );
        },
        deleteRecord: (_, _) async {},
      );

      final result = await repository.createDocument(
        spaceId: 'space-1',
        createdByUid: 'user-1',
        draft: const HealthRecordDraft(
          recipientId: 'recipient-1',
          appointmentId: 'appt-1',
          title: 'Summary',
          category: HealthRecordCategory.other,
        ),
        document: _pickedPdf(),
      );

      expect(
        result,
        isA<HealthRecordMutationFailed>().having(
          (r) => r.code,
          'code',
          HealthRecordFailureCode.permissionDenied,
        ),
      );
      expect(events, ['upload', 'createRecord', 'cleanup']);
      expect(cleanedPath, 'spaces/space-1/files/rec-200');
    });

    test('deletes Firestore record first then deletes Storage file', () async {
      final events = <String>[];
      final record = HealthRecord(
        id: 'rec-1',
        recipientId: 'recipient-1',
        appointmentId: 'appt-1',
        title: 'Summary',
        category: HealthRecordCategory.other,
        createdByUid: 'user-1',
        files: [
          HealthRecordFile(
            fileId: 'rec-1',
            storagePath: 'spaces/space-1/files/rec-1',
            originalName: 'summary.pdf',
            contentType: HealthDocumentContentTypes.pdf,
            sizeBytes: 4,
            uploadedByUid: 'user-1',
            uploadedAt: DateTime.utc(2026, 1, 2),
          ),
        ],
      );

      final repository = FirebaseHealthRecordRepository.withHandlers(
        watchHealthRecords: (_) => const Stream.empty(),
        allocateId: (_) => 'unused',
        uploadFile: (_, _, _) async {},
        deleteFile: (path) async => events.add('deleteFile:$path'),
        readFile: (_, _) async => Uint8List(0),
        createRecord: (_, _, _) async {},
        deleteRecord: (spaceId, recordId) async =>
            events.add('deleteRecord:$spaceId/$recordId'),
      );

      final result = await repository.deleteRecord(
        spaceId: 'space-1',
        record: record,
      );

      expect(result, isA<HealthRecordMutationSuccess>());
      expect(events, [
        'deleteRecord:space-1/rec-1',
        'deleteFile:spaces/space-1/files/rec-1',
      ]);
    });

    test(
      'returns success if Storage delete fails after record deletion',
      () async {
        final record = HealthRecord(
          id: 'rec-1',
          recipientId: 'recipient-1',
          title: 'Summary',
          category: HealthRecordCategory.other,
          createdByUid: 'user-1',
          files: [
            HealthRecordFile(
              fileId: 'rec-1',
              storagePath: 'spaces/space-1/files/rec-1',
              originalName: 'summary.pdf',
              contentType: HealthDocumentContentTypes.pdf,
              sizeBytes: 4,
              uploadedByUid: 'user-1',
              uploadedAt: DateTime.utc(2026, 1, 2),
            ),
          ],
        );

        final repository = FirebaseHealthRecordRepository.withHandlers(
          watchHealthRecords: (_) => const Stream.empty(),
          allocateId: (_) => 'unused',
          uploadFile: (_, _, _) async {},
          deleteFile: (_) async => throw FirebaseException(
            plugin: 'firebase_storage',
            code: 'unknown',
          ),
          readFile: (_, _) async => Uint8List(0),
          createRecord: (_, _, _) async {},
          deleteRecord: (_, _) async {},
        );

        final result = await repository.deleteRecord(
          spaceId: 'space-1',
          record: record,
        );

        expect(result, isA<HealthRecordMutationSuccess>());
      },
    );

    test(
      'reads file bytes with max size limit and maps Storage errors',
      () async {
        int? requestedMaxSize;
        final expectedBytes = Uint8List.fromList(const [1, 2, 3, 4]);
        final repository = FirebaseHealthRecordRepository.withHandlers(
          watchHealthRecords: (_) => const Stream.empty(),
          allocateId: (_) => 'unused',
          uploadFile: (_, _, _) async {},
          deleteFile: (_) async {},
          readFile: (path, maxSize) async {
            requestedMaxSize = maxSize;
            if (path.endsWith('missing')) {
              throw FirebaseException(
                plugin: 'firebase_storage',
                code: 'object-not-found',
              );
            }
            if (path.endsWith('empty')) {
              return null;
            }
            return expectedBytes;
          },
          createRecord: (_, _, _) async {},
          deleteRecord: (_, _) async {},
        );

        final loaded = await repository.readFile(
          storagePath: 'spaces/space-1/files/rec-1',
        );
        expect(requestedMaxSize, HealthRecordRules.maxFileSizeBytes);
        expect(
          loaded,
          isA<HealthFileReadLoaded>().having(
            (r) => r.bytes,
            'bytes',
            expectedBytes,
          ),
        );

        final missing = await repository.readFile(
          storagePath: 'spaces/space-1/files/missing',
        );
        expect(
          missing,
          isA<HealthFileReadFailed>().having(
            (r) => r.code,
            'code',
            HealthRecordFailureCode.notFound,
          ),
        );

        final empty = await repository.readFile(
          storagePath: 'spaces/space-1/files/empty',
        );
        expect(
          empty,
          isA<HealthFileReadFailed>().having(
            (r) => r.code,
            'code',
            HealthRecordFailureCode.notFound,
          ),
        );
      },
    );

    test(
      'parses valid stream records and rejects malformed documents',
      () async {
        final stream = Stream<List<HealthRecordDocument>>.fromIterable([
          [
            (
              id: 'older',
              data: _rawRecord(
                fileId: 'older',
                title: 'Older',
                createdAt: DateTime.utc(2026, 1, 1),
              ),
            ),
            (
              id: 'newer',
              data: _rawRecord(
                fileId: 'newer',
                title: 'Newer',
                createdAt: DateTime.utc(2026, 1, 5),
              ),
            ),
          ],
          [
            (id: 'bad', data: {'title': 'Missing required fields'}),
          ],
        ]);
        final repository = FirebaseHealthRecordRepository.withHandlers(
          watchHealthRecords: (_) => stream,
          allocateId: (_) => 'unused',
          uploadFile: (_, _, _) async {},
          deleteFile: (_) async {},
          readFile: (_, _) async => Uint8List(0),
          createRecord: (_, _, _) async {},
          deleteRecord: (_, _) async {},
        );

        final results = await repository
            .watchHealthRecords(spaceId: 'space-1')
            .toList();

        expect(results, hasLength(2));
        final loaded = results.first as HealthRecordsLoaded;
        expect(loaded.records.map((r) => r.id), ['newer', 'older']);
        expect(
          results.last,
          isA<HealthRecordsFailed>().having(
            (r) => r.code,
            'code',
            HealthRecordFailureCode.invalidData,
          ),
        );
      },
    );
  });
}
