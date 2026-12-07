import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/firebase_collections.dart';
import '../../../../core/services/cloudinary_service.dart';

part 'edit_doctor_state.dart';

class EditDoctorCubit extends Cubit<EditDoctorState> {
  EditDoctorCubit() : super(EditDoctorInitial());

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController nameAndTitleController = TextEditingController();
  final TextEditingController specialtyController = TextEditingController();
  final TextEditingController experienceController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  String? currentPhotoUrl;
  File? pickedImage;

  Future<void> loadDoctorData() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        if (isClosed) return;
        emit(EditDoctorErrorState('User is not logged in'));
        return;
      }

      final doc = await _firestore
          .collection(FirebaseCollections.doctors)
          .doc(user.uid)
          .get();

      if (isClosed) return;
      if (!doc.exists || doc.data() == null) {
        return;
      }

      final data = doc.data()!;
      nameAndTitleController.text = (data['fullName'] ?? data['name'] ?? '')
          .toString();
      specialtyController.text = (data['specialty'] ?? '').toString();
      phoneController.text = (data['phoneNumber'] ?? '').toString();
      currentPhotoUrl = data['photoUrl'] as String?;

      final exp = data['experienceYears'] ?? data['experience'];
      if (exp != null) {
        experienceController.text = exp.toString();
      }
      emit(EditDoctorLoadedState());
    } catch (e) {
      if (!isClosed) emit(EditDoctorErrorState(e.toString()));
    }
  }

  Future<void> pickImage() async {
    try {
      final result = await FilePicker.pickFile(type: FileType.image);
      if (result != null && result.path != null) {
        pickedImage = File(result.path!);
        if (!isClosed) emit(EditDoctorImagePickedState());
      }
    } catch (e) {
      if (!isClosed) emit(EditDoctorErrorState('Could not pick image: $e'));
    }
  }

  Future<void> saveDoctorData() async {
    if (!formKey.currentState!.validate()) return;

    final user = _auth.currentUser;
    if (user == null) {
      if (!isClosed) emit(EditDoctorErrorState('User is not logged in'));
      return;
    }

    emit(EditDoctorLoadingState());
    try {
      final rawExp = experienceController.text.trim();
      final parsedIntExp = int.tryParse(rawExp);

      final Map<String, dynamic> updatedData = {
        'fullName': nameAndTitleController.text.trim(),
        'specialty': specialtyController.text.trim(),
        'phoneNumber': phoneController.text.trim(),
        'experienceYears': parsedIntExp ?? rawExp,
        'experience': FieldValue.delete(),
      };

      if (pickedImage != null) {
        final uploadedUrl = await CloudinaryService.uploadFile(pickedImage!);
        updatedData['photoUrl'] = uploadedUrl;
        currentPhotoUrl = uploadedUrl;
      }

      await _firestore
          .collection(FirebaseCollections.doctors)
          .doc(user.uid)
          .update(updatedData);

      if (isClosed) return;
      emit(EditDoctorSuccessState());
    } catch (e) {
      if (isClosed) return;
      emit(EditDoctorErrorState(e.toString()));
    }
  }

  @override
  Future<void> close() {
    nameAndTitleController.dispose();
    specialtyController.dispose();
    experienceController.dispose();
    phoneController.dispose();
    return super.close();
  }
}
