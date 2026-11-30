import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '/core/constants/firebase_collections.dart';

import 'prescription_state.dart';

class PrescriptionCubit extends Cubit<PrescriptionState> {
  final String patientId;
  final String doctorId;

  PrescriptionCubit({required this.patientId, required this.doctorId})
    : super(const PrescriptionState(sentItems: [])) {
    load_Data_of_prescription();
  }

  final db = FirebaseFirestore.instance;

  // دوكيومنت الروشتة الخاص بالمريض ده مع الدكتور ده
  DocumentReference<Map<String, dynamic>> get prescriptionDoc => db
      .collection(FirebaseCollections.prescriptions)
      .doc('${patientId}_$doctorId');

  // تحميل بيانات المريض والأدوية المحفوظة قبل كده
  Future<void> load_Data_of_prescription() async {
    final patient = await db
        .collection(FirebaseCollections.patients)
        .doc(patientId)
        .get();
    final prescription = await prescriptionDoc.get();

    final dob = (patient.data()?['dateOfBirth'] ?? '') as String;

    emit(
      PrescriptionState(
        sentItems: List<String>.from(prescription.data()?['items'] ?? []),
        patientName: patient.data()?['fullName'] ?? '',
        patientAge: dob.split(' (').first,
      ),
    );
  }

  // تقسيم النص وإضافة الأدوية للقائمة ثم حفظها
  void sendPrescription(String text) {
    final newItems = text
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();

    if (newItems.isEmpty) return;

    final allItems = [...state.sentItems, ...newItems];

    emit(
      PrescriptionState(
        sentItems: allItems,
        patientName: state.patientName,
        patientAge: state.patientAge,
      ),
    );

    prescriptionDoc.set({
      'patientId': patientId,
      'doctorId': doctorId,
      'items': allItems,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
