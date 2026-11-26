import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'edit_doctor_state.dart';

class EditDoctorCubit extends Cubit<EditDoctorState> {
  EditDoctorCubit() : super(EditDoctorInitial());

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController nameAndTitleController = TextEditingController(
    text: 'Dr. Jane Smith, MD',
  );
  final TextEditingController specialtyController = TextEditingController(
    text: 'General & Internal Medicine',
  );
  final TextEditingController experienceController = TextEditingController(
    text: '12 Years',
  );

  Future<void> saveDoctorData() async {
    if (formKey.currentState!.validate()) {
      emit(EditDoctorLoadingState());
      await Future.delayed(const Duration(seconds: 1));
      emit(EditDoctorSuccessState());
    }
  }

  @override
  Future<void> close() {
    nameAndTitleController.dispose();
    specialtyController.dispose();
    experienceController.dispose();
    return super.close();
  }
}
