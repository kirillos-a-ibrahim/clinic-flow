abstract class RecordsDirectoryState {}

class RecordsDirectoryInitial extends RecordsDirectoryState {}

class RecordsDirectoryLoading extends RecordsDirectoryState {}

class RecordsDirectoryLoaded extends RecordsDirectoryState {
  final String doctorName;
  final String? doctorPhotoUrl;
  final List<Map<String, dynamic>> patients;
  final Map<String, dynamic>? currentNextPatient;
  final List<Map<String, dynamic>> queuePatients;
  final DateTime selectedQueueDate;

  RecordsDirectoryLoaded(
    this.patients, {
    this.doctorName = 'Doctor',
    this.doctorPhotoUrl,
    this.currentNextPatient,
    this.queuePatients = const [],
    DateTime? selectedQueueDate,
  }) : selectedQueueDate = selectedQueueDate ?? DateTime.now();

  RecordsDirectoryLoaded copyWith({
    List<Map<String, dynamic>>? patients,
    String? doctorName,
    String? doctorPhotoUrl,
    Map<String, dynamic>? currentNextPatient,
    List<Map<String, dynamic>>? queuePatients,
    DateTime? selectedQueueDate,
  }) {
    return RecordsDirectoryLoaded(
      patients ?? this.patients,
      doctorName: doctorName ?? this.doctorName,
      doctorPhotoUrl: doctorPhotoUrl ?? this.doctorPhotoUrl,
      currentNextPatient: currentNextPatient ?? this.currentNextPatient,
      queuePatients: queuePatients ?? this.queuePatients,
      selectedQueueDate: selectedQueueDate ?? this.selectedQueueDate,
    );
  }
}

class RecordsDirectoryError extends RecordsDirectoryState {
  final String message;

  RecordsDirectoryError(this.message);
}
