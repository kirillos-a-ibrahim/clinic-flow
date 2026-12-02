import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/firebase_collections.dart';

part 'edit_doctor_state.dart';

class EditDoctorCubit extends Cubit<EditDoctorState> {
  EditDoctorCubit() : super(EditDoctorInitial());

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController nameAndTitleController = TextEditingController();
  final TextEditingController specialtyController = TextEditingController();
  final TextEditingController experienceController = TextEditingController();

  Future<void> loadDoctorData() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        emit(EditDoctorErrorState('User is not logged in'));
        return;
      }

      final doc = await _firestore
          .collection(FirebaseCollections.doctors)
          .doc(user.uid)
          .get();

      if (!doc.exists || doc.data() == null) {
        return;
      }

      final data = doc.data()!;
      nameAndTitleController.text = (data['fullName'] ?? data['name'] ?? '')
          .toString();
      specialtyController.text = (data['specialty'] ?? '').toString();

      final exp = data['experienceYears'] ?? data['experience'];
      if (exp != null) {
        experienceController.text = exp.toString();
      }
    } catch (e) {
      emit(EditDoctorErrorState(e.toString()));
    }
  }

  Future<void> saveDoctorData() async {
    if (!formKey.currentState!.validate()) return;

    final user = _auth.currentUser;
    if (user == null) {
      emit(EditDoctorErrorState('User is not logged in'));
      return;
    }

    emit(EditDoctorLoadingState());
    try {
      final rawExp = experienceController.text.trim();
      final parsedIntExp = int.tryParse(rawExp);

      final Map<String, dynamic> updatedData = {
        'fullName': nameAndTitleController.text.trim(),
        'specialty': specialtyController.text.trim(),
        'experienceYears': parsedIntExp ?? rawExp,
        'experience': FieldValue.delete(),
      };

      await _firestore
          .collection(FirebaseCollections.doctors)
          .doc(user.uid)
          .update(updatedData);

      emit(EditDoctorSuccessState());
    } catch (e) {
      emit(EditDoctorErrorState(e.toString()));
    }
  }

  @override
  Future<void> close() {
    nameAndTitleController.dispose();
    specialtyController.dispose();
    experienceController.dispose();
    return super.close();
  }
}
