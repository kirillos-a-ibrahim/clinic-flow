import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '/core/constants/firebase_collections.dart';

import 'prescription_state.dart';

class PrescriptionCubit extends Cubit<PrescriptionState> {
  final String patientId;
  final String doctorId;

  PrescriptionCubit({required this.patientId, required this.doctorId})
    : super(const PrescriptionState(sentItems: [])) {
    loadPrescriptionData();
  }

  final db = FirebaseFirestore.instance;
  String _doctorName = 'Doctor';

  DocumentReference<Map<String, dynamic>> get prescriptionDoc => db
      .collection(FirebaseCollections.prescriptions)
      .doc('${patientId}_$doctorId');

  Future<String> _resolveDoctorName() async {
    if (_doctorName != 'Doctor' && _doctorName.trim().isNotEmpty) {
      return _doctorName;
    }
    try {
      final doc = await db
          .collection(FirebaseCollections.doctors)
          .doc(doctorId)
          .get();
      final fullName = doc.data()?['fullName']?.toString().trim() ?? '';
      if (fullName.isNotEmpty) {
        _doctorName = fullName;
        return _doctorName;
      }
    } catch (_) {}
    final authName =
        FirebaseAuth.instance.currentUser?.displayName?.trim() ?? '';
    if (authName.isNotEmpty) {
      _doctorName = authName;
    }
    return _doctorName;
  }

  Future<void> loadPrescriptionData() async {
    try {
      final results = await Future.wait([
        db.collection(FirebaseCollections.patients).doc(patientId).get(),
        prescriptionDoc.get(),
        db.collection(FirebaseCollections.doctors).doc(doctorId).get(),
      ]);

      final patient = results[0];
      final prescription = results[1];
      final doctor = results[2];

      final doctorData = doctor.data();
      final patientData = patient.data();

      final fullName = doctorData?['fullName']?.toString().trim() ?? '';
      if (fullName.isNotEmpty) {
        _doctorName = fullName;
      }

      final doctorPhoto = doctorData?['photoUrl']?.toString().trim() ?? '';
      final patientPhoto = patientData?['photoUrl']?.toString().trim() ?? '';
      final bloodGroup = patientData?['bloodGroup']?.toString().trim() ?? '';
      final dob = (patientData?['dateOfBirth'] ?? '') as String;

      if (isClosed) return;
      emit(
        PrescriptionState(
          sentItems: List<String>.from(prescription.data()?['items'] ?? []),
          patientName: patientData?['fullName'] ?? '',
          patientAge: dob.split(' (').first,
          patientBloodGroup: bloodGroup,
          doctorName: _doctorName,
          doctorPhotoUrl: doctorPhoto.isNotEmpty ? doctorPhoto : null,
          patientPhotoUrl: patientPhoto.isNotEmpty ? patientPhoto : null,
        ),
      );
    } catch (_) {}
  }

  Future<void> sendPrescription(String text) async {
    final newItems = text
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();

    if (newItems.isEmpty) return;

    final allItems = [...state.sentItems, ...newItems];
    final doctorName = await _resolveDoctorName();
    final summaryTitle = newItems.join(', ');

    final batch = db.batch();
    batch.set(prescriptionDoc, {
      'patientId': patientId,
      'doctorId': doctorId,
      'items': allItems,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    for (final item in newItems) {
      final recordRef = db.collection(FirebaseCollections.records).doc();
      batch.set(recordRef, {
        'patientId': patientId,
        'doctorId': doctorId,
        'doctorName': doctorName,
        'type': 'prescription',
        'title': item,
        'notes': '',
        'isNew': true,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }

    final notificationRef =
        db.collection(FirebaseCollections.notifications).doc();
    batch.set(notificationRef, {
      'patientId': patientId,
      'doctorId': doctorId,
      'doctorName': doctorName,
      'type': 'prescription_added',
      'title': 'New Prescription',
      'body': '$doctorName added a new prescription: $summaryTitle',
      'isRead': false,
      'createdAt': FieldValue.serverTimestamp(),
    });

    await batch.commit();

    if (isClosed) return;
    emit(
      PrescriptionState(
        sentItems: allItems,
        patientName: state.patientName,
        patientAge: state.patientAge,
        patientBloodGroup: state.patientBloodGroup,
        doctorName: doctorName,
        doctorPhotoUrl: state.doctorPhotoUrl,
        patientPhotoUrl: state.patientPhotoUrl,
      ),
    );
  }
}
