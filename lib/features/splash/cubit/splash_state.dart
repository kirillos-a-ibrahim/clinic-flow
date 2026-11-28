part of 'splash_cubit.dart';

abstract class SplashState {}

class SplashInitial extends SplashState {}

class SplashNavigateState extends SplashState {
  final String routeName;
  SplashNavigateState(this.routeName);
}