import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/firebase_collections.dart';
import '../../../../core/services/cloudinary_service.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../records/data/models/patient.dart';
import 'record_state.dart';

class RecordsCubit extends Cubit<RecordsState> {
  RecordsCubit() : super(RecordsState(selectedCategory: 0, records: [])) {
    loadRecords();
  }

  final db = FirebaseFirestore.instance;
  String get uid => FirebaseAuth.instance.currentUser?.uid ?? '';

  Future<void> loadRecords({bool showLoader = true}) async {
    if (uid.isEmpty) return;

    if (showLoader) {
      emit(state.copyWith(isLoading: true, clearError: true));
    }

    try {
      final results = await Future.wait<dynamic>([
        db
            .collection(FirebaseCollections.records)
            .where('patientId', isEqualTo: uid)
            .get(),
        db.collection(FirebaseCollections.patients).doc(uid).get(),
      ]);

      final snap = results[0] as QuerySnapshot<Map<String, dynamic>>;
      final patientDoc = results[1] as DocumentSnapshot<Map<String, dynamic>>;
      final patientData = patientDoc.data();
      final patientName = patientData?['fullName']?.toString().trim() ?? '';
      final photoUrl = patientData?['photoUrl']?.toString().trim() ?? '';

      final items = <MapEntry<DateTime, RecordItem>>[];

      for (final doc in snap.docs) {
        final data = doc.data();
        final type = data['type']?.toString() ?? '';
        if (type != 'prescription' && type != 'lab') continue;

        final isPrescription = type == 'prescription';
        final createdAt = data['createdAt'];
        final date =
            createdAt is Timestamp ? createdAt.toDate() : DateTime.now();
        final formattedDate = DateFormatter.date(date);
        final title = data['title']?.toString() ??
            (isPrescription ? 'Prescription' : 'Lab');
        final medications = isPrescription
            ? Prescription.parseMedications(data['medications'], title)
            : const <String>[];

        items.add(
          MapEntry(
            date,
            RecordItem(
              id: doc.id,
              title: title,
              date: formattedDate,
              isPrescription: isPrescription,
              isNew: data['isNew'] == true,
              fileUrl: data['fileUrl'] as String?,
              notes: data['notes'] as String?,
              deleteToken: data['deleteToken'] as String?,
              doctorName: data['doctorName'] as String?,
              medications: medications,
            ),
          ),
        );
      }

      items.sort((a, b) => b.key.compareTo(a.key));

      if (isClosed) return;
      emit(
        state.copyWith(
          records: items.map((e) => e.value).toList(),
          isLoading: false,
          clearError: true,
          patientName: patientName.isNotEmpty ? patientName : null,
          patientPhotoUrl: photoUrl.isNotEmpty ? photoUrl : null,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: 'Unable to load records',
        ),
      );
    }
  }

  void changeCategory(int index) {
    emit(state.copyWith(selectedCategory: index));
  }

  Future<void> uploadRecord({
    required File file,
    required String title,
  }) async {
    if (uid.isEmpty) {
      throw Exception('User not signed in');
    }

    emit(state.copyWith(isUploading: true));
    try {
      final result = await CloudinaryService.uploadFileWithDeleteToken(file);

      await db.collection(FirebaseCollections.records).add({
        'patientId': uid,
        'type': 'lab',
        'title': title,
        'fileUrl': result.url,
        'deleteToken': result.deleteToken,
        'isNew': true,
        'createdAt': FieldValue.serverTimestamp(),
      });

      await loadRecords(showLoader: false);
      if (!isClosed) {
        emit(state.copyWith(isUploading: false, selectedCategory: 0));
      }
    } catch (_) {
      if (!isClosed) {
        emit(state.copyWith(isUploading: false));
      }
      rethrow;
    }
  }

  Future<void> deleteRecord(RecordItem item) async {
    if (uid.isEmpty || item.id.isEmpty) {
      throw Exception('Record cannot be deleted');
    }

    if (item.deleteToken != null && item.deleteToken!.isNotEmpty) {
      await CloudinaryService.deleteByToken(item.deleteToken!);
    }

    await db.collection(FirebaseCollections.records).doc(item.id).delete();
    await loadRecords(showLoader: false);
  }
}
