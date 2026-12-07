import 'package:clinicflow/core/widgets/profile_avatar_image.dart';
import 'package:clinicflow/features/records/data/models/patient.dart';
import 'package:clinicflow/features/records_directory/cubit/records_directory_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('RecordsDirectoryState, Patient & ProfileAvatarImage', () {
    test('RecordsDirectoryLoaded stores doctor info and queue slices', () {
      final state = RecordsDirectoryLoaded(
        [
          {'id': 'p1', 'name': 'Patient One'},
        ],
        doctorName: 'Dr. Ehab Tawfik',
        doctorPhotoUrl: 'https://example.com/doctor.png',
        currentNextPatient: {'id': 'a1', 'name': 'Next Patient'},
        queuePatients: [
          {'id': 'a2', 'name': 'Queued Patient'},
        ],
      );

      expect(state.doctorName, 'Dr. Ehab Tawfik');
      expect(state.doctorPhotoUrl, 'https://example.com/doctor.png');
      expect(state.patients.length, 1);
      expect(state.currentNextPatient?['name'], 'Next Patient');
      expect(state.queuePatients.length, 1);

      final tomorrow = DateTime(2026, 12, 4);
      final updated = state.copyWith(selectedQueueDate: tomorrow);
      expect(updated.selectedQueueDate, tomorrow);
      expect(updated.doctorName, 'Dr. Ehab Tawfik');
    });

    test('Patient exposes counts, initials, and record file URLs', () {
      final patient = Patient(
        id: 'p1',
        code: 'CF-P1',
        name: 'Ahmed Ali Hassan',
        age: 31,
        bloodType: 'O+',
        avatarUrl: 'https://example.com/patient.jpg',
        prescriptions: [
          Prescription(
            id: 'rx1',
            medicationName: 'Panadol Extra',
            date: DateTime(2026, 12, 2),
          ),
        ],
        labReports: [
          LabReport(
            id: 'lab1',
            title: 'CBC.pdf',
            date: DateTime(2026, 12, 2),
            fileUrl: 'https://example.com/cbc.pdf',
          ),
        ],
      );

      expect(patient.initials, 'AA');
      expect(patient.prescriptionsCount, 1);
      expect(patient.labsCount, 1);
      expect(patient.labReports.first.fileUrl, 'https://example.com/cbc.pdf');

      expect(
        Prescription.parseMedications(['Panadol', 'Vitamin C'], 'Prescription'),
        ['Panadol', 'Vitamin C'],
      );
      expect(
        Prescription.parseMedications(null, 'Panadol Extra'),
        ['Panadol Extra'],
      );
    });

    test('ProfileAvatarImage.initialsFromName handles 0, 1, and 2+ words', () {
      expect(ProfileAvatarImage.initialsFromName('Hazem Ziad'), 'HZ');
      expect(ProfileAvatarImage.initialsFromName('Ahmed Ali Hassan'), 'AA');
      expect(ProfileAvatarImage.initialsFromName('Hazem'), 'H');
      expect(ProfileAvatarImage.initialsFromName('   '), '?');
      expect(ProfileAvatarImage.initialsFromName(null), '?');
    });
  });
}
