import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/firebase_collections.dart';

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

  Future<void> loadPatientData() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        emit(EditPatientErrorState('User is not logged in'));
        return;
      }

      final doc = await _firestore
          .collection(FirebaseCollections.patients)
          .doc(user.uid)
          .get();

      if (!doc.exists || doc.data() == null) {
        return;
      }

      final data = doc.data()!;
      fullNameController.text = (data['fullName'] ?? '').toString();

      final rawPhone = data['phoneNumber'] ?? data['phone'];
      phoneNumberController.text = (rawPhone ?? '').toString();

      final blood = (data['bloodGroup'] ?? '').toString();
      if (blood.isNotEmpty && bloodGroups.contains(blood)) {
        selectedBloodGroup = blood;
      }

      final dob = data['dateOfBirth'] ?? data['dob'];
      if (dob is Timestamp) {
        _initialDob = dob.toDate();
        dateOfBirthController.text = _formatDate(_initialDob!);
      } else if (dob is DateTime) {
        _initialDob = dob;
        dateOfBirthController.text = _formatDate(_initialDob!);
      } else if (dob != null && dob.toString().isNotEmpty) {
        dateOfBirthController.text = dob.toString();
        _initialDob = DateTime.tryParse(dob.toString());
      }

      emit(EditPatientBloodGroupChangedState(selectedBloodGroup));
    } catch (e) {
      emit(EditPatientErrorState(e.toString()));
    }
  }

  String _formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  void changeBloodGroup(String group) {
    selectedBloodGroup = group;
    emit(EditPatientBloodGroupChangedState(group));
  }

  Future<void> savePatientData() async {
    if (!formKey.currentState!.validate()) return;

    final user = _auth.currentUser;
    if (user == null) {
      emit(EditPatientErrorState('User is not logged in'));
      return;
    }

    emit(EditPatientLoadingState());
    try {
      final Map<String, dynamic> updatedData = {
        'fullName': fullNameController.text.trim(),
        'phoneNumber': phoneNumberController.text.trim(),
        'phone': FieldValue.delete(),
        'bloodGroup': selectedBloodGroup,
        'dob': FieldValue.delete(),
      };

      final dobText = dateOfBirthController.text.trim();
      final parsedDob = DateTime.tryParse(dobText);
      if (parsedDob != null) {
        updatedData['dateOfBirth'] = Timestamp.fromDate(parsedDob);
      } else if (_initialDob != null) {
        updatedData['dateOfBirth'] = Timestamp.fromDate(_initialDob!);
      } else if (dobText.isNotEmpty) {
        updatedData['dateOfBirth'] = dobText;
      }

      await _firestore
          .collection(FirebaseCollections.patients)
          .doc(user.uid)
          .update(updatedData);

      emit(EditPatientSuccessState());
    } catch (e) {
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
