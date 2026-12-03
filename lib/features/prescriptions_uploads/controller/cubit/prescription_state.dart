class PrescriptionState {
  final List<String> sentItems;
  final String patientName;
  final String patientAge;
  final String patientBloodGroup;
  final String doctorName;
  final String? doctorPhotoUrl;
  final String? patientPhotoUrl;

  const PrescriptionState({
    required this.sentItems,
    this.patientName = '',
    this.patientAge = '',
    this.patientBloodGroup = '',
    this.doctorName = 'Doctor',
    this.doctorPhotoUrl,
    this.patientPhotoUrl,
  });
}
