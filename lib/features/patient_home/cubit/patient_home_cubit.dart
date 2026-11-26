import 'package:flutter_bloc/flutter_bloc.dart';

part 'patient_home_state.dart';

class PatientHomeCubit extends Cubit<PatientHomeState> {
  PatientHomeCubit() : super(PatientHomeInitial());

  int currentIndex = 0;
  bool isAvailable = true;

  void changeNavIndex(int index) {
    currentIndex = index;
    emit(PatientHomeNavChangedState(currentIndex));
  }
}
