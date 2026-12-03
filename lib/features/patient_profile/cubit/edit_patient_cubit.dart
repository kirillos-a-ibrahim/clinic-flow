import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/firebase_collections.dart';
import '../../../../core/services/cloudinary_service.dart';

part 'edit_patient_state.dart';

class EditPatientCubit extends Cubit<EditPatientState> {
  EditPatientCubit() : super(EditPatientInitial());

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static const List<String> bloodGroups = [
    'A+',
    'A-',
    'B+',
    'B-',
    'AB+',
    'AB-',
    'O+',
    'O-',
  ];

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController dateOfBirthController = TextEditingController();
  final TextEditingController phoneNumberController = TextEditingController();

  String selectedBloodGroup = 'A+';
  DateTime? _initialDob;
  String? currentPhotoUrl;
  File? pickedImage;

  String _formatDobWithAge(DateTime date) {
    final now = DateTime.now();
    var age = now.year - date.year;
    if (now.month < date.month ||
        (now.month == date.month && now.day < date.day)) {
      age--;
    }
    if (age < 0) age = 0;
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$age years (${date.year}-$month-$day)';
  }

  DateTime? _extractBirthDate(String text) {
    final match =
        RegExp(r'(\d{4})[-/](\d{1,2})[-/](\d{1,2})').firstMatch(text);
    if (match != null) {
      final year = int.tryParse(match.group(1)!);
      final month = int.tryParse(match.group(2)!);
      final day = int.tryParse(match.group(3)!);
      if (year != null && month != null && day != null) {
        return DateTime(year, month, day);
      }
    }
    return DateTime.tryParse(text);
  }

  Future<void> loadPatientData() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        if (isClosed) return;
        emit(EditPatientErrorState('User is not logged in'));
        return;
      }

      final doc = await _firestore
          .collection(FirebaseCollections.patients)
          .doc(user.uid)
          .get();

      if (isClosed) return;
      if (!doc.exists || doc.data() == null) {
        return;
      }

      final data = doc.data()!;
      fullNameController.text = (data['fullName'] ?? '').toString();

      final rawPhone = data['phoneNumber'] ?? data['phone'];
      phoneNumberController.text = (rawPhone ?? '').toString();
      currentPhotoUrl = data['photoUrl'] as String?;

      final blood = (data['bloodGroup'] ?? '').toString();
      if (blood.isNotEmpty && bloodGroups.contains(blood)) {
        selectedBloodGroup = blood;
      }

      final dob = data['dateOfBirth'] ?? data['dob'];
      if (dob is Timestamp) {
        _initialDob = dob.toDate();
        dateOfBirthController.text = _formatDobWithAge(_initialDob!);
      } else if (dob is DateTime) {
        _initialDob = dob;
        dateOfBirthController.text = _formatDobWithAge(_initialDob!);
      } else if (dob != null && dob.toString().trim().isNotEmpty) {
        final rawText = dob.toString().trim();
        _initialDob = _extractBirthDate(rawText);
        dateOfBirthController.text =
            _initialDob != null ? _formatDobWithAge(_initialDob!) : rawText;
      }

      emit(EditPatientBloodGroupChangedState(selectedBloodGroup));
    } catch (e) {
      if (isClosed) return;
      emit(EditPatientErrorState(e.toString()));
    }
  }

  Future<void> pickDateOfBirth(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _initialDob ?? DateTime(1995, 1, 1),
      firstDate: DateTime(1930),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      _initialDob = picked;
      dateOfBirthController.text = _formatDobWithAge(picked);
      if (!isClosed) emit(EditPatientDatePickedState());
    }
  }

  Future<void> pickImage() async {
    try {
      final result = await FilePicker.pickFile(type: FileType.image);
      if (result != null && result.path != null) {
        pickedImage = File(result.path!);
        if (!isClosed) emit(EditPatientImagePickedState());
      }
    } catch (e) {
      if (!isClosed) emit(EditPatientErrorState('Could not pick image: $e'));
    }
  }

  void changeBloodGroup(String group) {
    selectedBloodGroup = group;
    emit(EditPatientBloodGroupChangedState(group));
  }

  Future<void> savePatientData() async {
    if (!formKey.currentState!.validate()) return;

    final user = _auth.currentUser;
    if (user == null) {
      if (!isClosed) emit(EditPatientErrorState('User is not logged in'));
      return;
    }

    emit(EditPatientLoadingState());
    try {
      final Map<String, dynamic> updatedData = {
        'fullName': fullNameController.text.trim(),
        'phoneNumber': phoneNumberController.text.trim(),
        'phone': FieldValue.delete(),
        'bloodGroup': selectedBloodGroup,
        'dateOfBirth': dateOfBirthController.text.trim(),
        'dob': FieldValue.delete(),
      };

      if (pickedImage != null) {
        final uploadedUrl = await CloudinaryService.uploadFile(pickedImage!);
        updatedData['photoUrl'] = uploadedUrl;
        currentPhotoUrl = uploadedUrl;
      }

      await _firestore
          .collection(FirebaseCollections.patients)
          .doc(user.uid)
          .update(updatedData);

      if (isClosed) return;
      emit(EditPatientSuccessState());
    } catch (e) {
      if (isClosed) return;
      emit(EditPatientErrorState(e.toString()));
    }
  }

  @override
  Future<void> close() {
    fullNameController.dispose();
    dateOfBirthController.dispose();
    phoneNumberController.dispose();
    return super.close();
  }
}
