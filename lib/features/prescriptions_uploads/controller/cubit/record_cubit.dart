import 'package:flutter_bloc/flutter_bloc.dart';
import 'record_state.dart';

class RecordsCubit extends Cubit<RecordsState> {
  RecordsCubit()
    : super(
        RecordsState(
          selectedCategory: 0,
          records: [
            RecordItem(
              title: 'Blood Test',
              date: 'Oct 01, 2024',
              isPrescription: false,
            ),
            RecordItem(
              title: 'Doctor Prescription',
              date: 'Oct 02, 2024',
              isPrescription: true,
            ),
            RecordItem(
              title: 'X-Ray Report',
              date: 'Oct 03, 2024',
              isPrescription: false,
            ),
            RecordItem(
              title: 'Medical Prescription',
              date: 'Oct 04, 2024',
              isPrescription: true,
            ),
            RecordItem(
              title: 'Lab Results',
              date: 'Oct 05, 2024',
              isPrescription: false,
            ),
          ],
        ),
      );

  void changeCategory(int index) {
    emit(state.copyWith(selectedCategory: index));
  }

  void uploadRecord(RecordItem item) {
    List<RecordItem> newRecords = [item, ...state.records];

    emit(state.copyWith(records: newRecords, selectedCategory: 0));
  }
}
