part of 'patient_home_cubit.dart';

abstract class PatientHomeState {}

class PatientHomeInitial extends PatientHomeState {}

class PatientHomeLoading extends PatientHomeState {}

class PatientHomeLoaded extends PatientHomeState {
  final Map<String, dynamic> patientData;
  final Map<String, dynamic> doctorData;
  final String doctorPhone;
  final String? upcomingVisitText;
  final String? upcomingVisitStatus;
  final bool hasUnreadNotifications;

  PatientHomeLoaded({
    required this.patientData,
    required this.doctorData,
    this.doctorPhone = '',
    this.upcomingVisitText,
    this.upcomingVisitStatus,
    this.hasUnreadNotifications = false,
  });
}

class PatientHomeError extends PatientHomeState {
  final String message;

  PatientHomeError(this.message);
}

class PatientHomeNavChangedState extends PatientHomeState {
  final int currentIndex;

  PatientHomeNavChangedState(this.currentIndex);
}
