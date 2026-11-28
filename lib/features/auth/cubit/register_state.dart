part of 'register_cubit.dart';

@immutable
abstract class RegisterState {}

class RegisterInitial extends RegisterState {}

class RegisterDatePickedState extends RegisterState {}

class RegisterPhoneVerificationState extends RegisterState {
  final bool isPhoneVerified;
  RegisterPhoneVerificationState(this.isPhoneVerified);
}

class RegisterBloodGroupChangedState extends RegisterState {}

class RegisterPasswordVisibilityChangedState extends RegisterState {}

class RegisterSuccessState extends RegisterState {}