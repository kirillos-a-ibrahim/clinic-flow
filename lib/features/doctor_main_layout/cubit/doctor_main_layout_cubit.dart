import 'package:flutter_bloc/flutter_bloc.dart';

part 'doctor_main_layout_state.dart';

class DoctorMainLayoutCubit extends Cubit<DoctorMainLayoutState> {
  DoctorMainLayoutCubit() : super(DoctorMainLayoutInitial());

  int currentIndex = 0;

  void changeTab(int index) {
    currentIndex = index;
    emit(DoctorMainLayoutTabChanged());
  }
}
