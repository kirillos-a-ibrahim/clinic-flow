part of 'patient_home_cubit.dart';

abstract class PatientHomeState {}

class PatientHomeInitial extends PatientHomeState {}

class PatientHomeNavChangedState extends PatientHomeState {
  final int currentIndex;
  PatientHomeNavChangedState(this.currentIndex);
}
