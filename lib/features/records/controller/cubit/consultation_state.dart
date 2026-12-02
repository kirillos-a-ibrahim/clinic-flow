import '../../data/models/patient.dart';

enum ConsultationTab { prescriptions, labTests }

enum ConsultationStatus { initial, loading, success, failure }

class ConsultationState {
  const ConsultationState({
    required this.patient,
    this.tab = ConsultationTab.prescriptions,
    this.status = ConsultationStatus.initial,
    this.prescriptions = const [],
    this.labReports = const [],
    this.errorMessage,
  });

  final Patient patient;
  final ConsultationTab tab;
  final ConsultationStatus status;

  final List<Prescription> prescriptions;
  final List<LabReport> labReports;

  final String? errorMessage;

  ConsultationState copyWith({
    ConsultationTab? tab,
    ConsultationStatus? status,
    List<Prescription>? prescriptions,
    List<LabReport>? labReports,
    String? errorMessage,
  }) {
    return ConsultationState(
      patient: patient,
      tab: tab ?? this.tab,
      status: status ?? this.status,
      prescriptions: prescriptions ?? this.prescriptions,
      labReports: labReports ?? this.labReports,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
