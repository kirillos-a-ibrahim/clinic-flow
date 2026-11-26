part of 'edit_doctor_cubit.dart';

@immutable
abstract class EditDoctorState {}

class EditDoctorInitial extends EditDoctorState {}

class EditDoctorLoadingState extends EditDoctorState {}

class EditDoctorSuccessState extends EditDoctorState {}
