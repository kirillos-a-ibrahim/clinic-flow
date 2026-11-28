import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'register_state.dart';

class RegisterCubit extends Cubit<RegisterState> {
  RegisterCubit() : super(RegisterInitial());

  static const List<String> bloodGroups = [
    'A+', 'A-', 'B+', 'B-', 'O+', 'O-', 'AB+', 'AB-',
  ];

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController dateOfBirthController = TextEditingController();
  final TextEditingController phoneNumberController = TextEditingController();
  bool isPhoneVerified = false;
  bool isPasswordObscured = true;
  String? selectedBloodGroup;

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
      dateOfBirthController.text =
          '$age years (${picked.year}-$month-$day)';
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

  void register() {
    if (formKey.currentState!.validate()) {
      emit(RegisterSuccessState());
    }
  }

  @override
  Future<void> close() {
    fullNameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    dateOfBirthController.dispose();
    phoneNumberController.dispose();
    return super.close();
  }
}