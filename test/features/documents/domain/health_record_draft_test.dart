import 'dart:typed_data';

import 'package:app_medicament/features/documents/domain/entities/health_record.dart';
import 'package:app_medicament/features/documents/domain/entities/health_record_file.dart';
import 'package:app_medicament/features/documents/domain/value_objects/health_record_draft.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('HealthRecordRules', () {
    test('validates title required and max length', () {
      expect(HealthRecordRules.validateTitle(null), HealthRecordTextError.required);
      expect(HealthRecordRules.validateTitle('   '), HealthRecordTextError.required);
      expect(
        HealthRecordRules.validateTitle('a' * (HealthRecordRules.maxTitleLength + 1)),
        HealthRecordTextError.tooLong,
      );
      expect(HealthRecordRules.validateTitle('  Visit summary  '), isNull);
    });

    test('validates notes max length', () {
      expect(HealthRecordRules.validateNotes(null), isNull);
      expect(HealthRecordRules.validateNotes(''), isNull);
      expect(
        HealthRecordRules.validateNotes('n' * (HealthRecordRules.maxNotesLength + 1)),
        HealthRecordTextError.tooLong,
      );
    });

    test('normalizes file names from paths', () {
      expect(
        HealthRecordRules.normalizeOriginalName('/tmp/folder/report.pdf'),
        'report.pdf',
      );
      expect(
        HealthRecordRules.normalizeOriginalName(r'C:\Users\demo\scan.png'),
        'scan.png',
      );
    });

    test('validates picked documents for presence, size, name, and type', () {
      expect(
        HealthRecordRules.validateDocument(null),
        HealthRecordFileError.required,
      );
      expect(
        HealthRecordRules.validateDocument(
          PickedHealthDocument(
            originalName: 'empty.pdf',
            contentType: HealthDocumentContentTypes.pdf,
            bytes: Uint8List(0),
          ),
        ),
        HealthRecordFileError.empty,
      );
      expect(
        HealthRecordRules.validateDocument(
          PickedHealthDocument(
            originalName: '   ',
            contentType: HealthDocumentContentTypes.pdf,
            bytes: Uint8List.fromList(const [1, 2, 3]),
          ),
        ),
        HealthRecordFileError.invalidName,
      );
      expect(
        HealthRecordRules.validateDocument(
          PickedHealthDocument(
            originalName: 'note.txt',
            contentType: 'text/plain',
            bytes: Uint8List.fromList(const [1, 2, 3]),
          ),
        ),
        HealthRecordFileError.unsupportedType,
      );
      expect(
        HealthRecordRules.validateDocument(
          PickedHealthDocument(
            originalName: 'huge.pdf',
            contentType: HealthDocumentContentTypes.pdf,
            bytes: Uint8List(HealthRecordRules.maxFileSizeBytes + 1),
          ),
        ),
        HealthRecordFileError.tooLarge,
      );
      expect(
        HealthRecordRules.validateDocument(
          PickedHealthDocument(
            originalName: 'prescription.pdf',
            contentType: HealthDocumentContentTypes.pdf,
            bytes: Uint8List.fromList(const [1, 2, 3]),
          ),
        ),
        isNull,
      );
    });

    test('builds exact space-scoped storage path', () {
      expect(
        HealthRecordRules.storagePath(spaceId: 'space-1', fileId: 'file_2'),
        'spaces/space-1/files/file_2',
      );
    });

    test('parses category wire values', () {
      expect(
        HealthRecordCategory.fromWireValue('prescription'),
        HealthRecordCategory.prescription,
      );
      expect(
        HealthRecordCategory.fromWireValue('doctor_note'),
        HealthRecordCategory.doctorNote,
      );
      expect(
        HealthRecordCategory.fromWireValue('medical_history'),
        HealthRecordCategory.medicalHistory,
      );
      expect(
        HealthRecordCategory.fromWireValue('other'),
        HealthRecordCategory.other,
      );
      expect(HealthRecordCategory.fromWireValue('unknown'), isNull);
    });
  });
}

