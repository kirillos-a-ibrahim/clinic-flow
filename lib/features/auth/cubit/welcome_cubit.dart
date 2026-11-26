import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/utils/validators.dart';

part 'welcome_state.dart';

class WelcomeCubit extends Cubit<WelcomeState> {
  WelcomeCubit() : super(WelcomeInitial());

  bool isPatient = true;
  bool isValidInput = false;
  bool isPasswordObscured = true;
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  void changeRole(bool patientSelected) {
    isPatient = patientSelected;
    emit(WelcomeChangeRoleState(isPatient));
  }

  void togglePasswordVisibility() {
    isPasswordObscured = !isPasswordObscured;
    emit(WelcomePasswordVisibilityState(isPasswordObscured));
  }

  void validateEmailOrPhoneInput(String value) {
    isValidInput = AppValidators.validateEmailOrPhone(value) == null;
    emit(WelcomeInputValidationState(isValidInput));
  }

  void login() {
    if (formKey.currentState!.validate()) {
      emit(WelcomeLoginSuccessState());
    }
  }

  @override
  Future<void> close() {
    emailController.dispose();
    passwordController.dispose();
    return super.close();
  }
}
