import 'package:clinicflow/features/records/data/models/records_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/patient.dart';
import 'consultation_state.dart';

class ConsultationCubit extends Cubit<ConsultationState> {
  ConsultationCubit(Patient patient)
    : super(ConsultationState(patient: patient));

  final RecordsRepository _repository = RecordsRepository();

  Future<void> loadRecords() async {
    if (state.status == ConsultationStatus.loading) return;

    emit(state.copyWith(status: ConsultationStatus.loading));

    try {
      final records = await _repository.getPatientRecords(state.patient.id);

      if (isClosed) return;

      emit(
        state.copyWith(
          status: ConsultationStatus.success,
          prescriptions: records.prescriptions,
          labReports: records.labReports,
        ),
      );
    } catch (_) {
      if (isClosed) return;

      emit(
        state.copyWith(
          status: ConsultationStatus.failure,
          errorMessage: 'Unable to load medical records',
        ),
      );
    }
  }

  void selectTab(ConsultationTab tab) {
    emit(state.copyWith(tab: tab));
  }
}
