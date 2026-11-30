import 'dart:io';

import 'package:clinicflow/features/prescriptions_uploads/data/lab_file_validator.dart';
import 'package:clinicflow/features/records/data/models/patient.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('directory adapter carries known facts without fabricating documents or clinical facts', () {
    final patient = Patient.fromDirectory({
      'name': 'Selected Patient',
      'age': '45',
      'bloodGroup': 'B+',
      'prescriptions': 3,
      'labs': 1,
      'isActive': false,
    });
    expect(patient.name, 'Selected Patient');
    expect(patient.age, 45);
    expect(patient.bloodType, 'B+');
    expect(patient.id, isEmpty);
    expect(patient.gender, 'Not recorded');
    expect(patient.prescriptions, isEmpty);
    expect(patient.hasLoadedDocuments, isFalse);
    expect(patient.isCoverageVerified, isFalse);
  });
  test('accepts supported non-empty files within the size limit', () {
    for (final name in ['lab.pdf', 'scan.JPG', 'photo.jpeg', 'image.png']) {
      LabFileValidator.validateMetadata(name, LabFileValidator.maxBytes);
    }
  });

  test('rejects unsupported, unreadable, empty, and oversized files', () {
    for (final name in ['lab.exe', 'lab.pdf.exe', 'file', '.']) {
      expect(
        () => LabFileValidator.validateMetadata(name, 100),
        throwsFormatException,
      );
    }
    for (final size in [null, 0, -1, LabFileValidator.maxBytes + 1]) {
      expect(
        () => LabFileValidator.validateMetadata('lab.pdf', size),
        throwsFormatException,
      );
    }
  });

  test(
    'checks PDF, JPEG, and PNG magic bytes instead of trusting extensions',
    () {
      LabFileValidator.validateHeader('lab.pdf', [
        0x25,
        0x50,
        0x44,
        0x46,
        0x2d,
      ]);
      LabFileValidator.validateHeader('lab.jpeg', [0xff, 0xd8, 0xff]);
      LabFileValidator.validateHeader('lab.png', [
        0x89,
        0x50,
        0x4e,
        0x47,
        0x0d,
        0x0a,
        0x1a,
        0x0a,
      ]);
      for (final bytes in [
        <int>[],
        [0xff],
        [1, 2, 3, 4, 5],
      ]) {
        expect(
          () => LabFileValidator.validateHeader('lab.pdf', bytes),
          throwsFormatException,
        );
      }
      expect(
        () => LabFileValidator.validateHeader('lab.png', [0xff, 0xd8, 0xff]),
        throwsFormatException,
      );
    },
  );

  test(
    'Firestore collection paths are always referenced through shared constants',
    () {
      final literals = RegExp(r"""\.collection\s*\(\s*['"]""");
      final violations = Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'))
          .where((file) => literals.hasMatch(file.readAsStringSync()))
          .map((file) => file.path)
          .toList();
      expect(
        violations,
        isEmpty,
        reason: 'Use FirebaseCollections for every Firestore collection path.',
      );
    },
  );
}
