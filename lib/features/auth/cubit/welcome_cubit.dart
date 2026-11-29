import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/utils/validators.dart';

part 'welcome_state.dart';

class WelcomeCubit extends Cubit<WelcomeState> {
  WelcomeCubit() : super(WelcomeInitial());

  bool isValidInput = false;
  bool isPasswordObscured = true;
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  void togglePasswordVisibility() {
    isPasswordObscured = !isPasswordObscured;
    emit(WelcomePasswordVisibilityState(isPasswordObscured));
  }

  void validateEmailInput(String value) {
    isValidInput = AppValidators.validateEmail(value) == null;
    emit(WelcomeInputValidationState(isValidInput));
  }

  Future<void> login() async {
    if (!formKey.currentState!.validate()) return;

    emit(WelcomeLoadingState());

    try {
      final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text,
      );

      final uid = credential.user!.uid;
      final doctorDoc = await FirebaseFirestore.instance
          .collection('doctors')
          .doc(uid)
          .get();

      emit(WelcomeLoginSuccessState(doctorDoc.exists));
    } on FirebaseAuthException catch (e) {
      String message = 'Login failed, please try again.';
      if (e.code == 'user-not-found' ||
          e.code == 'wrong-password' ||
          e.code == 'invalid-credential') {
        message = 'Incorrect email or password.';
      } else if (e.code == 'invalid-email') {
        message = 'Please enter a valid email.';
      }
      emit(WelcomeErrorState(message));
    } catch (_) {
      emit(WelcomeErrorState('Something went wrong, check your connection.'));
    }
  }

  @override
  Future<void> close() {
    emailController.dispose();
    passwordController.dispose();
    return super.close();
  }
}