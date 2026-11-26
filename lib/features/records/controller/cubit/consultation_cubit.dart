import 'consultation_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/patient.dart';

class ConsultationCubit extends Cubit<ConsultationState> {
  ConsultationCubit(Patient patient)
    : super(ConsultationState(patient: patient));

  void selectTab(ConsultationTab tab) {
    emit(ConsultationState(patient: state.patient, tab: tab));
  }
}
