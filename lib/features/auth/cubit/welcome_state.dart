part of 'welcome_cubit.dart';

@immutable
abstract class WelcomeState {}

class WelcomeInitial extends WelcomeState {}

class WelcomeChangeRoleState extends WelcomeState {
  final bool isPatient;
  WelcomeChangeRoleState(this.isPatient);
}

class WelcomePasswordVisibilityState extends WelcomeState {
  final bool isPasswordObscured;
  WelcomePasswordVisibilityState(this.isPasswordObscured);
}

class WelcomeInputValidationState extends WelcomeState {
  final bool isValidInput;
  WelcomeInputValidationState(this.isValidInput);
}

class WelcomeLoginSuccessState extends WelcomeState {}
