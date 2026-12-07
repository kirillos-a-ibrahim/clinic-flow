import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/firebase_collections.dart';
import '../../../../core/utils/date_formatter.dart';
import 'prescription_state.dart';

class PrescriptionCubit extends Cubit<PrescriptionState> {
  final String patientId;
  final String doctorId;
  final String? recordId;

  PrescriptionCubit({
    required this.patientId,
    required this.doctorId,
    this.recordId,
    List<String>? initialMedications,
  }) : super(
          PrescriptionState(
            draftMedications: (initialMedications ?? const [])
                .map((e) => e.trim())
                .where((e) => e.isNotEmpty)
                .toList(),
          ),
        ) {
    loadPrescriptionData();
  }

  final db = FirebaseFirestore.instance;
  String _doctorName = 'Doctor';

  bool get isEditMode => recordId != null && recordId!.trim().isNotEmpty;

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
        db.collection(FirebaseCollections.doctors).doc(doctorId).get(),
      ]);

      final patient = results[0];
      final doctor = results[1];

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
        state.copyWith(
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

  void addMedications(String rawText) {
    final newItems = rawText
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();

    if (newItems.isEmpty) return;

    emit(
      state.copyWith(
        draftMedications: [...state.draftMedications, ...newItems],
      ),
    );
  }

  void removeMedication(int index) {
    if (index < 0 || index >= state.draftMedications.length) return;
    final updated = List<String>.from(state.draftMedications)..removeAt(index);
    emit(state.copyWith(draftMedications: updated));
  }

  Future<bool> savePrescription(String pendingText) async {
    final extraItems = pendingText
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
    final medicationsList = [...state.draftMedications, ...extraItems];

    if (medicationsList.isEmpty) {
      return false;
    }

    emit(state.copyWith(isSaving: true));
    try {
      if (isEditMode) {
        await db
            .collection(FirebaseCollections.records)
            .doc(recordId!.trim())
            .update({
          'medications': medicationsList,
          'notes': medicationsList.join('\n'),
        });
      } else {
        final doctorName = await _resolveDoctorName();
        final title = 'Prescription • ${DateFormatter.date(DateTime.now())}';
        final summary = medicationsList.join(', ');

        final batch = db.batch();
        final recordRef = db.collection(FirebaseCollections.records).doc();
        batch.set(recordRef, {
          'patientId': patientId,
          'doctorId': doctorId,
          'doctorName': doctorName,
          'type': 'prescription',
          'title': title,
          'medications': medicationsList,
          'notes': medicationsList.join('\n'),
          'isNew': true,
          'createdAt': FieldValue.serverTimestamp(),
        });

        final notificationRef =
            db.collection(FirebaseCollections.notifications).doc();
        batch.set(notificationRef, {
          'patientId': patientId,
          'doctorId': doctorId,
          'doctorName': doctorName,
          'type': 'prescription_added',
          'title': 'New Prescription',
          'body': '$doctorName added a new prescription: $summary',
          'isRead': false,
          'createdAt': FieldValue.serverTimestamp(),
        });

        await batch.commit();
      }

      if (!isClosed) {
        emit(
          state.copyWith(
            draftMedications: medicationsList,
            isSaving: false,
          ),
        );
      }
      return true;
    } catch (_) {
      if (!isClosed) {
        emit(state.copyWith(isSaving: false));
      }
      rethrow;
    }
  }

  Future<void> deletePrescription() async {
    if (!isEditMode) return;
    emit(state.copyWith(isSaving: true));
    try {
      await db
          .collection(FirebaseCollections.records)
          .doc(recordId!.trim())
          .delete();
    } finally {
      if (!isClosed) {
        emit(state.copyWith(isSaving: false));
      }
    }
  }
}
