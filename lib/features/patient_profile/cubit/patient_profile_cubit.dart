import 'package:flutter_bloc/flutter_bloc.dart';

part 'patient_profile_state.dart';

class PatientProfileCubit extends Cubit<PatientProfileState> {
  PatientProfileCubit() : super(PatientProfileInitial());

  int currentIndex = 3;

  void changeNavIndex(int index) {
    currentIndex = index;
    emit(PatientProfileNavChangedState(currentIndex));
  }
}
