class RecordItem {
  String title;
  String date;
  bool isPrescription;
  bool isNew;

  RecordItem({
    required this.title,
    required this.date,
    required this.isPrescription,
    this.isNew = false,
  });
}

class RecordsState {
  final int selectedCategory;
  final List<RecordItem> records;
  final bool isSelectingFile;

  RecordsState({
    required this.selectedCategory,
    required this.records,
    this.isSelectingFile = false,
  });

  RecordsState copyWith({
    int? selectedCategory,
    List<RecordItem>? records,
    bool? isSelectingFile,
  }) {
    return RecordsState(
      selectedCategory: selectedCategory ?? this.selectedCategory,
      records: records ?? this.records,
      isSelectingFile: isSelectingFile ?? this.isSelectingFile,
    );
  }
}
