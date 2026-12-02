import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/firebase_collections.dart';
import 'confirmed_appointment_state.dart';

class ConfirmedAppointmentCubit extends Cubit<ConfirmedAppointmentState> {
  ConfirmedAppointmentCubit() : super(const ConfirmedAppointmentState());

  // نفس القيم اللي شاشة Doctor Queue وBookingCubit بيستخدموها.
  static const String _statusBooked = 'waiting';
  static const String _statusCancelled = 'cancelled';

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  void _emitSafe(ConfirmedAppointmentState s) {
    if (!isClosed) emit(s);
  }

  /// بيجيب أقرب حجز جاي للمريض الحالي.
  Future<void> load() async {
    _emitSafe(state.copyWith(
      status: ConfirmedStatus.loading,
      clearMessage: true,
    ));

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        _emitSafe(state.copyWith(
          status: ConfirmedStatus.error,
          message: 'Please log in first.',
        ));
        return;
      }

      final snap = await _firestore
          .collection(FirebaseCollections.appointments)
          .where('patientId', isEqualTo: user.uid)
          .where('status', isEqualTo: _statusBooked)
          .get();

      final now = DateTime.now();
      final startOfToday = DateTime(now.year, now.month, now.day);

      final upcoming = snap.docs.where((d) {
        final t = d.data()['appointmentTime'];
        return t is Timestamp && !t.toDate().isBefore(startOfToday);
      }).toList()
        ..sort((a, b) {
          final ta = a.data()['appointmentTime'] as Timestamp;
          final tb = b.data()['appointmentTime'] as Timestamp;
          return ta.compareTo(tb);
        });

      if (upcoming.isEmpty) {
        _emitSafe(state.copyWith(
          status: ConfirmedStatus.empty,
          clearAppointment: true,
        ));
        return;
      }

      final first = upcoming.first;
      final data = first.data();

      // التخصص مش متخزن في الحجز، فبنجيبه من بيانات الدكتور.
      var specialty = '';
      final doctorId = data['doctorId'];
      if (doctorId is String && doctorId.isNotEmpty) {
        final doctorDoc = await _firestore
            .collection(FirebaseCollections.doctors)
            .doc(doctorId)
            .get();
        specialty = (doctorDoc.data()?['specialty'] ?? '').toString();
      }

      _emitSafe(state.copyWith(
        status: ConfirmedStatus.loaded,
        appointment: AppointmentInfo(
          id: first.id,
          doctorName: (data['doctorName'] ?? '').toString(),
          specialty: specialty,
          time: (data['appointmentTime'] as Timestamp).toDate(),
        ),
      ));
    } catch (_) {
      _emitSafe(state.copyWith(
        status: ConfirmedStatus.error,
        message: 'Could not load your appointment, check your connection.',
      ));
    }
  }

  /// بيرجع null لو الإلغاء نجح، أو رسالة الخطأ.
  Future<String?> cancel() async {
    final appointment = state.appointment;
    if (appointment == null) return 'No appointment to cancel.';

    _emitSafe(state.copyWith(isBusy: true));
    try {
      await _firestore
          .collection(FirebaseCollections.appointments)
          .doc(appointment.id)
          .update({'status': _statusCancelled});
      _emitSafe(state.copyWith(isBusy: false));
      return null;
    } catch (_) {
      _emitSafe(state.copyWith(isBusy: false));
      return 'Could not cancel the appointment, please try again.';
    }
  }
}