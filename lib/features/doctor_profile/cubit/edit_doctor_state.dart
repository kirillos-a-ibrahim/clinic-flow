part of 'edit_doctor_cubit.dart';

@immutable
abstract class EditDoctorState {}

class EditDoctorInitial extends EditDoctorState {}

class EditDoctorLoadedState extends EditDoctorState {}

class EditDoctorImagePickedState extends EditDoctorState {}

class EditDoctorLoadingState extends EditDoctorState {}

class EditDoctorSuccessState extends EditDoctorState {}

class EditDoctorErrorState extends EditDoctorState {
  final String message;

  EditDoctorErrorState(this.message);
}
