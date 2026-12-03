import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/firebase_collections.dart';
import '../../../../core/utils/date_formatter.dart';
import 'booking_state.dart';

class BookingCubit extends Cubit<BookingState> {
  final String? rescheduleAppointmentId;

  BookingCubit({String? doctorId, this.rescheduleAppointmentId})
      : super(_initialState()) {
    _init(doctorId);
  }

  // TODO: غيّريها للقيمة اللي Doctor Queue بتستخدمها للحجز اللي مستني.
  static const String _statusBooked = 'waiting';
  static const String _statusCancelled = 'cancelled';

  // مواعيد العيادة. المحجوز منها بييجي من Firestore.
  static const List<List<int>> _clinicTimes = [
    [8, 30], [9, 0], [9, 30], [10, 0], [10, 30], [11, 0],
    [14, 0], [15, 0], [16, 15], [17, 0],
  ];

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// آخر حجز اتعمل (بنبعته لشاشة التأكيد).
  String? lastAppointmentId;

  static BookingState _initialState() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return BookingState(
      today: today,
      windowStart: today,
      selectedDate: today,
      slots: const [],
    );
  }

  void _emitSafe(BookingState s) {
    if (!isClosed) emit(s);
  }

  static String _dateKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static String _ageLabel(String? dateOfBirth) {
    final m = RegExp(r'^(\d+)').firstMatch(dateOfBirth ?? '');
    return m == null ? '' : '${m.group(1)} yrs';
  }

  // ---------- تحميل الدكتور ----------

  Future<void> _init(String? doctorId) async {
    try {
      final doctors = _firestore.collection(FirebaseCollections.doctors);
      DocumentSnapshot<Map<String, dynamic>>? doc;

      if (doctorId != null) {
        doc = await doctors.doc(doctorId).get();
      } else {
        final snap = await doctors.limit(1).get();
        if (snap.docs.isNotEmpty) doc = snap.docs.first;
      }

      if (doc == null || !doc.exists) {
        _emitSafe(state.copyWith(
          isLoading: false,
          errorMessage: 'Doctor not found',
        ));
        return;
      }

      final data = doc.data()!;
      final photo =
      (data['photoUrl'] ?? data['imageUrl'] ?? data['avatarUrl'] ?? '')
          .toString();

      var patientName = '';
      var patientPhoto = '';
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final patientDoc = await _firestore
            .collection(FirebaseCollections.patients)
            .doc(user.uid)
            .get();
        final p = patientDoc.data();
        patientName =
            (p?['fullName'] ?? user.displayName ?? '').toString().trim();
        patientPhoto = (p?['photoUrl'] ?? '').toString().trim();
      }

      _emitSafe(state.copyWith(
        doctorId: doc.id,
        doctorName: (data['fullName'] ?? '').toString(),
        specialty: (data['specialty'] ?? '').toString(),
        doctorPhoto: photo,
        patientName: patientName,
        patientPhoto: patientPhoto,
      ));
      await _loadSlots(state.selectedDate);
    } catch (_) {
      _emitSafe(state.copyWith(
        isLoading: false,
        errorMessage: 'Could not load doctor, check your connection.',
      ));
    }
  }

  // ---------- تحميل المواعيد ----------

  Future<void> _loadSlots(DateTime day) async {
    _emitSafe(state.copyWith(isLoading: true, clearError: true));
    try {
      final snap = await _firestore
          .collection(FirebaseCollections.appointments)
          .where('doctorId', isEqualTo: state.doctorId)
          .where('dateKey', isEqualTo: _dateKey(day))
          .get();

      final taken = <String>{};
      for (final d in snap.docs) {
        final data = d.data();
        if (data['status'] == _statusCancelled) continue;
        final slot = data['timeSlot'];
        if (slot is String) taken.add(slot);
      }

      if (state.selectedDate != day) return; // المستخدم غيّر اليوم تاني
      _emitSafe(state.copyWith(
        slots: _buildSlots(day, taken),
        isLoading: false,
      ));
    } catch (_) {
      if (state.selectedDate != day) return;
      _emitSafe(state.copyWith(
        slots: const [],
        isLoading: false,
        errorMessage: 'Could not load appointments, check your connection.',
      ));
    }
  }

  // الأحد: العيادة مقفولة. السبت: من 9 لـ 1. باقي الأيام: كل المواعيد.
  static List<TimeSlotModel> _buildSlots(DateTime day, Set<String> taken) {
    if (day.weekday == DateTime.sunday) return const [];
    final now = DateTime.now();
    return _clinicTimes
        .map((t) => DateTime(day.year, day.month, day.day, t[0], t[1]))
        .where((time) =>
    day.weekday != DateTime.saturday ||
        (time.hour >= 9 && time.hour < 13))
        .map((time) => TimeSlotModel(
      time: time,
      isBooked: taken.contains(DateFormatter.time(time)) ||
          time.isBefore(now),
    ))
        .toList();
  }

  // ---------- اختيارات المستخدم ----------

  void selectDate(DateTime date) {
    _emitSafe(state.copyWith(selectedDate: date, clearSlot: true));
    _loadSlots(date);
  }

  void selectSlot(DateTime time) {
    _emitSafe(state.copyWith(selectedSlot: time));
  }

  void nextWeek() => _shiftWindow(BookingState.visibleDays);

  void previousWeek() {
    if (state.canGoPrevious) _shiftWindow(-BookingState.visibleDays);
  }

  void _shiftWindow(int days) {
    final w = state.windowStart;
    var newStart = DateTime(w.year, w.month, w.day + days);
    if (newStart.isBefore(state.today)) newStart = state.today;
    _emitSafe(state.copyWith(
      windowStart: newStart,
      selectedDate: newStart,
      clearSlot: true,
    ));
    _loadSlots(newStart);
  }

  // ---------- تأكيد الحجز ----------

  /// بيرجع null لو الحجز نجح، أو رسالة الخطأ لو فشل.
  Future<String?> confirmBooking() async {
    final slot = state.selectedSlot;
    if (slot == null) return 'Please select a time';

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return 'Please log in first';
    if (state.doctorId.isEmpty) return 'Doctor is not loaded yet';

    _emitSafe(state.copyWith(isSubmitting: true));

    try {
      final patientDoc = await _firestore
          .collection(FirebaseCollections.patients)
          .doc(user.uid)
          .get();
      final p = patientDoc.data() ?? {};

      final hhmm =
          '${slot.hour.toString().padLeft(2, '0')}${slot.minute.toString().padLeft(2, '0')}';
      final docId = '${state.doctorId}_${_dateKey(slot)}_$hhmm';
      final ref =
      _firestore.collection(FirebaseCollections.appointments).doc(docId);

      await _firestore.runTransaction((tx) async {
        final existing = await tx.get(ref);
        if (existing.exists && existing.data()?['status'] != _statusCancelled) {
          throw const _SlotTakenException();
        }
        final oldId = rescheduleAppointmentId;
        if (oldId != null && oldId != docId) {
          tx.update(
            _firestore.collection(FirebaseCollections.appointments).doc(oldId),
            {'status': _statusCancelled},
          );
        }
        tx.set(ref, {
          'appointmentTime': Timestamp.fromDate(slot),
          'createdAt': FieldValue.serverTimestamp(),
          'dateKey': _dateKey(slot),
          'doctorId': state.doctorId,
          'doctorName': state.doctorName,
          'patientAge': _ageLabel(p['dateOfBirth'] as String?),
          'patientBloodGroup': (p['bloodGroup'] ?? '').toString(),
          'patientId': user.uid,
          'patientName': (p['fullName'] ?? user.displayName ?? '').toString(),
          'reason': 'General Consultation', // TODO: لو التيم عايز سبب الزيارة
          'status': _statusBooked,
          'timeSlot': DateFormatter.time(slot),
        });
      });

      lastAppointmentId = docId;
      _emitSafe(state.copyWith(isSubmitting: false));
      return null;
    } on _SlotTakenException {
      _emitSafe(state.copyWith(isSubmitting: false, clearSlot: true));
      await _loadSlots(state.selectedDate);
      return 'This time was just booked by someone else. Please choose another one.';
    } catch (_) {
      _emitSafe(state.copyWith(isSubmitting: false));
      return 'Could not book the appointment, please try again.';
    }
  }
}

class _SlotTakenException implements Exception {
  const _SlotTakenException();
}