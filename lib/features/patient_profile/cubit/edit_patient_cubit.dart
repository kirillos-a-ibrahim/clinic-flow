import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'edit_patient_state.dart';

class EditPatientCubit extends Cubit<EditPatientState> {
  EditPatientCubit() : super(EditPatientInitial());

  static const List<String> bloodGroups = [
    'A+',
    'A-',
    'B+',
    'B-',
    'AB+',
    'AB-',
    'O+',
    'O-',
  ];

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController fullNameController = TextEditingController(
    text: 'Anna Smith',
  );
  final TextEditingController dateOfBirthController = TextEditingController(
    text: '32 years (May 14, 1992)',
  );
  final TextEditingController phoneNumberController = TextEditingController(
    text: '+1 555 019-2834',
  );

  String selectedBloodGroup = 'A+';

  void changeBloodGroup(String group) {
    selectedBloodGroup = group;
    emit(EditPatientBloodGroupChangedState(group));
  }

  Future<void> savePatientData() async {
    if (formKey.currentState!.validate()) {
      emit(EditPatientLoadingState());
      await Future.delayed(const Duration(seconds: 1));
      emit(EditPatientSuccessState());
    }
  }

  @override
  Future<void> close() {
    fullNameController.dispose();
    dateOfBirthController.dispose();
    phoneNumberController.dispose();
    return super.close();
  }
}
