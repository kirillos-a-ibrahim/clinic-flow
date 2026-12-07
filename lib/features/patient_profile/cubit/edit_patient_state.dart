part of 'edit_patient_cubit.dart';

@immutable
abstract class EditPatientState {}

class EditPatientInitial extends EditPatientState {}

class EditPatientImagePickedState extends EditPatientState {}

class EditPatientDatePickedState extends EditPatientState {}

class EditPatientBloodGroupChangedState extends EditPatientState {
  final String selectedBloodGroup;
  EditPatientBloodGroupChangedState(this.selectedBloodGroup);
}

class EditPatientLoadingState extends EditPatientState {}

class EditPatientSuccessState extends EditPatientState {}

class EditPatientErrorState extends EditPatientState {
  final String message;
  EditPatientErrorState(this.message);
}
