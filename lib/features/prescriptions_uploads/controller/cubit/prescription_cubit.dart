import 'package:flutter_bloc/flutter_bloc.dart';

import 'prescription_state.dart';

class PrescriptionCubit extends Cubit<PrescriptionState> {
  PrescriptionCubit() : super(PrescriptionState(draftItems: []));

  // تقسيم النص وإضافة الأدوية للقائمة
  void addToDraft(String text) {
    final newItems = text
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();

    if (newItems.isEmpty) return;

    emit(PrescriptionState(draftItems: [...state.draftItems, ...newItems]));
  }
}
