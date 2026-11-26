class TimeSlotModel {
  final DateTime time;
  final bool isBooked;

  const TimeSlotModel({required this.time, required this.isBooked});
}

class BookingState {
  final DateTime today;
  final DateTime windowStart;
  final DateTime selectedDate;
  final DateTime? selectedSlot;
  final List<TimeSlotModel> slots;

  static const int visibleDays = 7;

  const BookingState({
    required this.today,
    required this.windowStart,
    required this.selectedDate,
    required this.slots,
    this.selectedSlot,
  });

  List<DateTime> get days => List.generate(
    visibleDays,
        (i) => windowStart.add(Duration(days: i)),
  );

  bool get canGoPrevious => windowStart.isAfter(today);

  int get availableCount => slots.where((s) => !s.isBooked).length;

  BookingState copyWith({
    DateTime? windowStart,
    DateTime? selectedDate,
    DateTime? selectedSlot,
    bool clearSlot = false,
    List<TimeSlotModel>? slots,
  }) {
    return BookingState(
      today: today,
      windowStart: windowStart ?? this.windowStart,
      selectedDate: selectedDate ?? this.selectedDate,
      selectedSlot: clearSlot ? null : (selectedSlot ?? this.selectedSlot),
      slots: slots ?? this.slots,
    );
  }
}