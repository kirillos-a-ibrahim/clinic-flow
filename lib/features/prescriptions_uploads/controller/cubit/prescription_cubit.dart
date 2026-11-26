import 'package:flutter_bloc/flutter_bloc.dart';
import 'prescription_state.dart';

class PrescriptionCubit extends Cubit<PrescriptionState> {
  PrescriptionCubit() : super(PrescriptionState(sentItems: []));

  // تقسيم النص وإضافة الأدوية للقائمة
  void sendPrescription(String text) {
    final newItems = text
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();

    if (newItems.isEmpty) return;

    emit(PrescriptionState(sentItems: [...state.sentItems, ...newItems]));
  }
}
