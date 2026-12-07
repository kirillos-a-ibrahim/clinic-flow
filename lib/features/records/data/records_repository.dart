import 'package:clinicflow/core/constants/firebase_collections.dart';
import 'package:clinicflow/features/records/data/models/patient.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RecordsRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<({List<Prescription> prescriptions, List<LabReport> labReports})>
  getPatientRecords(String patientId) async {
    if (patientId.trim().isEmpty) {
      throw ArgumentError('Patient ID is required');
    }

    final snapshot = await _firestore
        .collection(FirebaseCollections.records)
        .where('patientId', isEqualTo: patientId)
        .get();

    final prescriptions = <Prescription>[];
    final labReports = <LabReport>[];

    for (final doc in snapshot.docs) {
      final data = doc.data();

      final type = data['type'];
      final title = data['title'];
      final fileUrl = data['fileUrl'] as String?;
      final notes = data['notes'] as String?;
      final createdAt = data['createdAt'];

      if (type != 'prescription' && type != 'lab') {
        continue;
      }

      if (title is! String) {
        continue;
      }

      final date =
          createdAt is Timestamp ? createdAt.toDate() : DateTime.now();

      if (type == 'prescription') {
        prescriptions.add(
          Prescription(
            id: doc.id,
            title: title,
            date: date,
            medications: Prescription.parseMedications(
              data['medications'],
              title,
            ),
            fileUrl: fileUrl,
            notes: notes,
          ),
        );
      } else if (type == 'lab') {
        labReports.add(
          LabReport(
            id: doc.id,
            title: title,
            date: date,
            fileUrl: fileUrl,
            notes: notes,
          ),
        );
      }
    }

    prescriptions.sort((a, b) => b.date.compareTo(a.date));

    labReports.sort((a, b) => b.date.compareTo(a.date));

    return (prescriptions: prescriptions, labReports: labReports);
  }
}
