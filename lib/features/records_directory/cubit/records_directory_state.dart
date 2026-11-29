abstract class RecordsDirectoryState {}

class RecordsDirectoryInitial extends RecordsDirectoryState {}

class RecordsDirectoryLoading extends RecordsDirectoryState {}

class RecordsDirectoryLoaded extends RecordsDirectoryState {
  final String doctorName;
  final List<Map<String, dynamic>> patients;
  final Map<String, dynamic>? currentNextPatient;
  final List<Map<String, dynamic>> queuePatients;

  RecordsDirectoryLoaded(
    this.patients, {
    this.doctorName = 'Doctor',
    this.currentNextPatient,
    this.queuePatients = const [],
  });
}

class RecordsDirectoryError extends RecordsDirectoryState {
  final String message;

  RecordsDirectoryError(this.message);
}
