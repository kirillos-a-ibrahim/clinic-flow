import '../../../core/services/app_firebase.dart';
import '../../../core/constants/firebase_collections.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'register_state.dart';

class RegisterCubit extends Cubit<RegisterState> {
  RegisterCubit() : super(RegisterInitial());

  static const List<String> bloodGroups = [
    'A+',
    'A-',
    'B+',
    'B-',
    'O+',
    'O-',
    'AB+',
    'AB-',
  ];

  bool isPatient = true;
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController dateOfBirthController = TextEditingController();
  final TextEditingController phoneNumberController = TextEditingController();
  final TextEditingController specialtyController = TextEditingController();
  final TextEditingController experienceController = TextEditingController();
  bool isPhoneVerified = false;
  bool isPasswordObscured = true;
  String? selectedBloodGroup;

  void changeRole(bool patientSelected) {
    isPatient = patientSelected;
    formKey.currentState?.reset();
    emit(RegisterRoleChangedState(isPatient));
  }

  void togglePasswordVisibility() {
    isPasswordObscured = !isPasswordObscured;
    emit(RegisterPasswordVisibilityChangedState());
  }

  void pickDateOfBirth(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(1995, 1, 1),
      firstDate: DateTime(1930),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      final age = DateTime.now().year - picked.year;
      final day = picked.day.toString().padLeft(2, '0');
      final month = picked.month.toString().padLeft(2, '0');
      dateOfBirthController.text = '$age years (${picked.year}-$month-$day)';
      emit(RegisterDatePickedState());
    }
  }

  void checkPhoneVerification(String value) {
    isPhoneVerified = RegExp(r'^01[0-9]{9}$').hasMatch(value);
    emit(RegisterPhoneVerificationState(isPhoneVerified));
  }

  void selectBloodGroup(String group) {
    selectedBloodGroup = (selectedBloodGroup == group) ? null : group;
    emit(RegisterBloodGroupChangedState());
  }

  Future<void> register() async {
    if (!formKey.currentState!.validate()) return;

    emit(RegisterLoadingState());

    try {
      final credential = await AppFirebase.auth.createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text,
      );

      final uid = credential.user!.uid;
      final firestore = AppFirebase.firestore;

      if (isPatient) {
        await firestore.collection(FirebaseCollections.patients).doc(uid).set({
          'uid': uid,
          'role': 'patient',
          'fullName': fullNameController.text.trim(),
          'email': emailController.text.trim(),
          'dateOfBirth': dateOfBirthController.text.trim(),
          'phoneNumber': phoneNumberController.text.trim(),
          'bloodGroup': selectedBloodGroup ?? '',
          'createdAt': FieldValue.serverTimestamp(),
        });
      } else {
        await firestore.collection(FirebaseCollections.doctors).doc(uid).set({
          'uid': uid,
          'role': 'doctor',
          'fullName': fullNameController.text.trim(),
          'email': emailController.text.trim(),
          'specialty': specialtyController.text.trim(),
          'experience': experienceController.text.trim(),
          'createdAt': FieldValue.serverTimestamp(),
        });
      }

      emit(RegisterSuccessState(isPatient));
    } on FirebaseAuthException catch (e) {
      String message = 'Registration failed. Please try again.';
      if (e.code == 'email-already-in-use') {
        message = 'This email is already registered.';
      } else if (e.code == 'weak-password') {
        message = 'Password is too weak.';
      } else if (e.code == 'invalid-email') {
        message = 'Invalid email address.';
      }
      emit(RegisterErrorState(message));
    } catch (e) {
      emit(RegisterErrorState('Something went wrong: $e'));
    }
  }

  @override
  Future<void> close() {
    fullNameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    dateOfBirthController.dispose();
    phoneNumberController.dispose();
    specialtyController.dispose();
    experienceController.dispose();
    return super.close();
  }
}
