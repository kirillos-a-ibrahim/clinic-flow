import 'package:flutter_bloc/flutter_bloc.dart';

part 'doctor_profile_state.dart';

class DoctorProfileCubit extends Cubit<DoctorProfileState> {
  DoctorProfileCubit() : super(DoctorProfileInitial());

  int currentIndex = 2;

  void changeNavIndex(int index) {
    currentIndex = index;
    emit(DoctorProfileNavChangedState(currentIndex));
  }
}
