import 'package:flutter_bloc/flutter_bloc.dart';
import 'booking_state.dart';

class BookingCubit extends Cubit<BookingState> {
  BookingCubit() : super(_initialState());

  static BookingState _initialState() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return BookingState(
      today: today,
      windowStart: today,
      selectedDate: today,
      slots: _generateSlots(today),
    );
  }

  static List<TimeSlotModel> _generateSlots(DateTime day) {
    const times = [
      [8, 30], [9, 0], [9, 30], [10, 0], [10, 30], [11, 0],
      [14, 0], [15, 0], [16, 15], [17, 0],
    ];
    final now = DateTime.now();
    return List.generate(times.length, (i) {
      final time =
      DateTime(day.year, day.month, day.day, times[i][0], times[i][1]);
      final fakeBooked = (day.day + i) % 3 == 1;
      return TimeSlotModel(
        time: time,
        isBooked: fakeBooked || time.isBefore(now),
      );
    });
  }

  void selectDate(DateTime date) {
    emit(state.copyWith(
      selectedDate: date,
      slots: _generateSlots(date),
      clearSlot: true,
    ));
  }

  void selectSlot(DateTime time) {
    emit(state.copyWith(selectedSlot: time));
  }

  void nextWeek() => _shiftWindow(BookingState.visibleDays);

  void previousWeek() {
    if (state.canGoPrevious) _shiftWindow(-BookingState.visibleDays);
  }

  void _shiftWindow(int days) {
    var newStart = state.windowStart.add(Duration(days: days));
    if (newStart.isBefore(state.today)) newStart = state.today;
    emit(state.copyWith(
      windowStart: newStart,
      selectedDate: newStart,
      slots: _generateSlots(newStart),
      clearSlot: true,
    ));
  }
}