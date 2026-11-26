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

  RecordsState({required this.selectedCategory, required this.records});

  RecordsState copyWith({int? selectedCategory, List<RecordItem>? records}) {
    return RecordsState(
      selectedCategory: selectedCategory ?? this.selectedCategory,
      records: records ?? this.records,
    );
  }
}
