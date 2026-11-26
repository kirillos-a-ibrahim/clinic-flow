part of 'patient_profile_cubit.dart';

abstract class PatientProfileState {}

class PatientProfileInitial extends PatientProfileState {}

class PatientProfileNavChangedState extends PatientProfileState {
  final int currentIndex;
  PatientProfileNavChangedState(this.currentIndex);
}
