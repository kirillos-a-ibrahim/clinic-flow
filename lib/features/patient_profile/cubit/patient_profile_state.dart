part of 'patient_profile_cubit.dart';

abstract class PatientProfileState {}

class PatientProfileInitial extends PatientProfileState {}

class PatientProfileLoading extends PatientProfileState {}

class PatientProfileLoaded extends PatientProfileState {
  final Map<String, dynamic> patientData;
  final int? age;
  final bool hasUnreadNotifications;

  PatientProfileLoaded({
    required this.patientData,
    this.age,
    this.hasUnreadNotifications = false,
  });
}

class PatientProfileError extends PatientProfileState {
  final String message;

  PatientProfileError(this.message);
}

class PatientProfileSignedOut extends PatientProfileState {}

class PatientProfileNavChangedState extends PatientProfileState {
  final int currentIndex;

  PatientProfileNavChangedState(this.currentIndex);
}
