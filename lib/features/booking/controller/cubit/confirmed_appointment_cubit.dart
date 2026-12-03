import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/firebase_collections.dart';
import 'confirmed_appointment_state.dart';

class ConfirmedAppointmentCubit extends Cubit<ConfirmedAppointmentState> {
  ConfirmedAppointmentCubit() : super(const ConfirmedAppointmentState());

  static const String _statusBooked = 'waiting';
  static const String _statusInConsultation = 'in_consultation';
  static const String _statusCancelled = 'cancelled';

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  void _emitSafe(ConfirmedAppointmentState s) {
    if (!isClosed) emit(s);
  }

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

      final results = await Future.wait<dynamic>([
        _firestore
            .collection(FirebaseCollections.appointments)
            .where('patientId', isEqualTo: user.uid)
            .where('status', whereIn: [_statusBooked, _statusInConsultation])
            .get(),
        _firestore
            .collection(FirebaseCollections.patients)
            .doc(user.uid)
            .get(),
      ]);

      bool hasUnreadNotifications = false;
      try {
        final unreadSnap = await _firestore
            .collection(FirebaseCollections.notifications)
            .where('patientId', isEqualTo: user.uid)
            .where('isRead', isEqualTo: false)
            .limit(1)
            .get();
        hasUnreadNotifications = unreadSnap.docs.isNotEmpty;
      } catch (_) {}

      final snap = results[0] as QuerySnapshot<Map<String, dynamic>>;
      final patientDoc = results[1] as DocumentSnapshot<Map<String, dynamic>>;
      final p = patientDoc.data();
      final patientName =
          (p?['fullName'] ?? user.displayName ?? '').toString().trim();
      final patientPhoto = (p?['photoUrl'] ?? '').toString().trim();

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
          patientName: patientName,
          patientPhoto: patientPhoto,
          hasUnreadNotifications: hasUnreadNotifications,
        ));
        return;
      }

      final first = upcoming.first;
      final data = first.data();

      var specialty = '';
      var doctorPhoto = '';
      final doctorId = data['doctorId'];
      if (doctorId is String && doctorId.isNotEmpty) {
        final doctorDoc = await _firestore
            .collection(FirebaseCollections.doctors)
            .doc(doctorId)
            .get();
        final d = doctorDoc.data();
        specialty = (d?['specialty'] ?? '').toString();
        doctorPhoto =
            (d?['photoUrl'] ?? d?['imageUrl'] ?? '').toString().trim();
      }

      _emitSafe(state.copyWith(
        status: ConfirmedStatus.loaded,
        patientName: patientName,
        patientPhoto: patientPhoto,
        hasUnreadNotifications: hasUnreadNotifications,
        appointment: AppointmentInfo(
          id: first.id,
          doctorName: (data['doctorName'] ?? '').toString(),
          specialty: specialty,
          doctorPhoto: doctorPhoto,
          status: (data['status'] ?? _statusBooked).toString(),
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