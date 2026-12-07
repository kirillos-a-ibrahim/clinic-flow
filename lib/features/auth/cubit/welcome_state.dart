part of 'welcome_cubit.dart';

@immutable
abstract class WelcomeState {}

class WelcomeInitial extends WelcomeState {}

class WelcomePasswordVisibilityState extends WelcomeState {
  final bool isPasswordObscured;
  WelcomePasswordVisibilityState(this.isPasswordObscured);
}

class WelcomeInputValidationState extends WelcomeState {
  final bool isValidInput;
  WelcomeInputValidationState(this.isValidInput);
}

class WelcomeLoadingState extends WelcomeState {}

class WelcomeLoginSuccessState extends WelcomeState {
  final bool isDoctor;
  WelcomeLoginSuccessState(this.isDoctor);
}

class WelcomeErrorState extends WelcomeState {
  final String message;
  WelcomeErrorState(this.message);
}