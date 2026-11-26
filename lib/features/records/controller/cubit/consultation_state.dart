import '../../data/models/patient.dart';

enum ConsultationTab { prescriptions, labTests }

class ConsultationState {
  const ConsultationState({
    required this.patient,
    this.tab = ConsultationTab.prescriptions,
  });

  final Patient patient;
  final ConsultationTab tab;
}
