part of 'doctor_profile_cubit.dart';

abstract class DoctorProfileState {}

class DoctorProfileInitial extends DoctorProfileState {}

class DoctorProfileNavChangedState extends DoctorProfileState {
  final int currentIndex;
  DoctorProfileNavChangedState(this.currentIndex);
}
