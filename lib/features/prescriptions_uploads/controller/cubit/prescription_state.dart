class PrescriptionState {
  final List<String> draftMedications;
  final String patientName;
  final String patientAge;
  final String patientBloodGroup;
  final String doctorName;
  final String? doctorPhotoUrl;
  final String? patientPhotoUrl;
  final bool isSaving;

  const PrescriptionState({
    required this.draftMedications,
    this.patientName = '',
    this.patientAge = '',
    this.patientBloodGroup = '',
    this.doctorName = 'Doctor',
    this.doctorPhotoUrl,
    this.patientPhotoUrl,
    this.isSaving = false,
  });

  PrescriptionState copyWith({
    List<String>? draftMedications,
    String? patientName,
    String? patientAge,
    String? patientBloodGroup,
    String? doctorName,
    String? doctorPhotoUrl,
    String? patientPhotoUrl,
    bool? isSaving,
  }) {
    return PrescriptionState(
      draftMedications: draftMedications ?? this.draftMedications,
      patientName: patientName ?? this.patientName,
      patientAge: patientAge ?? this.patientAge,
      patientBloodGroup: patientBloodGroup ?? this.patientBloodGroup,
      doctorName: doctorName ?? this.doctorName,
      doctorPhotoUrl: doctorPhotoUrl ?? this.doctorPhotoUrl,
      patientPhotoUrl: patientPhotoUrl ?? this.patientPhotoUrl,
      isSaving: isSaving ?? this.isSaving,
    );
  }
}
