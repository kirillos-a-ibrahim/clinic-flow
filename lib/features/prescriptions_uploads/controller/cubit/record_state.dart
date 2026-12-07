class RecordItem {
  final String id;
  final String title;
  final String date;
  final bool isPrescription;
  final bool isNew;
  final String? fileUrl;
  final String? notes;
  final String? deleteToken;
  final String? doctorName;
  final List<String> medications;

  RecordItem({
    required this.id,
    required this.title,
    required this.date,
    required this.isPrescription,
    this.isNew = false,
    this.fileUrl,
    this.notes,
    this.deleteToken,
    this.doctorName,
    this.medications = const [],
  });
}

class RecordsState {
  final int selectedCategory;
  final List<RecordItem> records;
  final bool isLoading;
  final bool isUploading;
  final String? errorMessage;
  final String? patientName;
  final String? patientPhotoUrl;

  RecordsState({
    required this.selectedCategory,
    required this.records,
    this.isLoading = false,
    this.isUploading = false,
    this.errorMessage,
    this.patientName,
    this.patientPhotoUrl,
  });

  RecordsState copyWith({
    int? selectedCategory,
    List<RecordItem>? records,
    bool? isLoading,
    bool? isUploading,
    String? errorMessage,
    bool clearError = false,
    String? patientName,
    String? patientPhotoUrl,
  }) {
    return RecordsState(
      selectedCategory: selectedCategory ?? this.selectedCategory,
      records: records ?? this.records,
      isLoading: isLoading ?? this.isLoading,
      isUploading: isUploading ?? this.isUploading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      patientName: patientName ?? this.patientName,
      patientPhotoUrl: patientPhotoUrl ?? this.patientPhotoUrl,
    );
  }
}
