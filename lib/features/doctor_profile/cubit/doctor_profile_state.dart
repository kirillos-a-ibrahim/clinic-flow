part of 'doctor_profile_cubit.dart';

abstract class DoctorProfileState {}

class DoctorProfileInitial extends DoctorProfileState {}

class DoctorProfileLoading extends DoctorProfileState {}

class DoctorProfileLoaded extends DoctorProfileState {
  final Map<String, dynamic> doctorData;

  DoctorProfileLoaded(this.doctorData);
}

class DoctorProfileSignedOut extends DoctorProfileState {}

class DoctorProfileError extends DoctorProfileState {
  final String message;

  DoctorProfileError(this.message);
}

class DoctorProfileNavChangedState extends DoctorProfileState {
  final int currentIndex;

  DoctorProfileNavChangedState(this.currentIndex);
}
