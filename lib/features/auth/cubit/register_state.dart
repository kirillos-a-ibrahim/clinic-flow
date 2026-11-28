part of 'register_cubit.dart';

@immutable
abstract class RegisterState {}

class RegisterInitial extends RegisterState {}

class RegisterRoleChangedState extends RegisterState {
  final bool isPatient;
  RegisterRoleChangedState(this.isPatient);
}

class RegisterDatePickedState extends RegisterState {}

class RegisterPhoneVerificationState extends RegisterState {
  final bool isPhoneVerified;
  RegisterPhoneVerificationState(this.isPhoneVerified);
}

class RegisterBloodGroupChangedState extends RegisterState {}

class RegisterPasswordVisibilityChangedState extends RegisterState {}

class RegisterLoadingState extends RegisterState {}

class RegisterSuccessState extends RegisterState {
  final bool isPatient;
  RegisterSuccessState(this.isPatient);
}

class RegisterErrorState extends RegisterState {
  final String message;
  RegisterErrorState(this.message);
}