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

  final bool isLoading;
  final bool isSubmitting;
  final String? errorMessage;

  final String doctorId;
  final String doctorName;
  final String specialty;
  final String doctorPhoto;
  final String patientName;
  final String patientPhoto;

  static const int visibleDays = 7;

  const BookingState({
    required this.today,
    required this.windowStart,
    required this.selectedDate,
    required this.slots,
    this.selectedSlot,
    this.isLoading = true,
    this.isSubmitting = false,
    this.errorMessage,
    this.doctorId = '',
    this.doctorName = '',
    this.specialty = '',
    this.doctorPhoto = '',
    this.patientName = '',
    this.patientPhoto = '',
  });

  List<DateTime> get days => List.generate(
    visibleDays,
        (i) => DateTime(windowStart.year, windowStart.month, windowStart.day + i),
  );

  bool get canGoPrevious => windowStart.isAfter(today);

  int get availableCount => slots.where((s) => !s.isBooked).length;

  BookingState copyWith({
    DateTime? windowStart,
    DateTime? selectedDate,
    DateTime? selectedSlot,
    bool clearSlot = false,
    List<TimeSlotModel>? slots,
    bool? isLoading,
    bool? isSubmitting,
    String? errorMessage,
    bool clearError = false,
    String? doctorId,
    String? doctorName,
    String? specialty,
    String? doctorPhoto,
    String? patientName,
    String? patientPhoto,
  }) {
    return BookingState(
      today: today,
      windowStart: windowStart ?? this.windowStart,
      selectedDate: selectedDate ?? this.selectedDate,
      selectedSlot: clearSlot ? null : (selectedSlot ?? this.selectedSlot),
      slots: slots ?? this.slots,
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      doctorId: doctorId ?? this.doctorId,
      doctorName: doctorName ?? this.doctorName,
      specialty: specialty ?? this.specialty,
      doctorPhoto: doctorPhoto ?? this.doctorPhoto,
      patientName: patientName ?? this.patientName,
      patientPhoto: patientPhoto ?? this.patientPhoto,
    );
  }
}