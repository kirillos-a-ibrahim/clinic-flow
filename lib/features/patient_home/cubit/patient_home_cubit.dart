import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/firebase_collections.dart';

part 'patient_home_state.dart';

class PatientHomeCubit extends Cubit<PatientHomeState> {
  PatientHomeCubit() : super(PatientHomeInitial());

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  int currentIndex = 0;
  bool isAvailable = true;

  void changeNavIndex(int index) {
    currentIndex = index;
    emit(PatientHomeNavChangedState(currentIndex));
  }

  Future<void> loadHomeData() async {
    emit(PatientHomeLoading());
    try {
      final user = _auth.currentUser;
      if (user == null) {
        emit(PatientHomeError('User is not logged in'));
        return;
      }

      // 1. بيانات المريض
      final patientDoc = await _firestore
          .collection(FirebaseCollections.patients)
          .doc(user.uid)
          .get();
      final patientData = patientDoc.data() ?? <String, dynamic>{};

      // 2. بيانات الطبيب
      final doctorsSnapshot = await _firestore
          .collection(FirebaseCollections.doctors)
          .limit(1)
          .get();
      final doctorData = doctorsSnapshot.docs.isNotEmpty
          ? doctorsSnapshot.docs.first.data()
          : <String, dynamic>{};

      if (doctorData.containsKey('isAvailable')) {
        isAvailable = doctorData['isAvailable'] == true;
      }

      // 3. أقرب موعد قادم للمريض
      String? visitText;
      String? visitStatus;

      final appointmentsSnapshot = await _firestore
          .collection(FirebaseCollections.appointments)
          .where('patientId', isEqualTo: user.uid)
          .get();

      if (appointmentsSnapshot.docs.isNotEmpty) {
        final now = DateTime.now();
        final validAppointments = List.empty(growable: true);

        for (final doc in appointmentsSnapshot.docs) {
          final data = doc.data();
          final status = (data['status'] ?? '').toString().trim().toLowerCase();

          // نستبعد المواعيد الملغية أو المنتهية
          if (status == 'cancelled' ||
              status == 'canceled' ||
              status == 'completed') {
            continue;
          }

          final parsedDate = _extractAppointmentDate(data);
          // نحتفظ بالموعد لو تاريخه لسه جاي (أو لو التاريخ نص مش متحدد بس حالته confirmed/upcoming)
          if (parsedDate == null ||
              !parsedDate.isBefore(now.subtract(const Duration(minutes: 30)))) {
            validAppointments.add({...data, '_parsedDate': parsedDate});
          }
        }

        if (validAppointments.isNotEmpty) {
          // ترتيب المواعيد من الأقرب للأبعد
          validAppointments.sort((a, b) {
            final DateTime? da = a['_parsedDate'] as DateTime?;
            final DateTime? db = b['_parsedDate'] as DateTime?;
            if (da == null && db == null) return 0;
            if (da == null) return 1;
            if (db == null) return -1;
            return da.compareTo(db);
          });

          final nextAppt = validAppointments.first;
          final rawStatus = (nextAppt['status'] ?? 'Confirmed').toString();
          visitStatus = rawStatus.isNotEmpty
              ? '${rawStatus[0].toUpperCase()}${rawStatus.substring(1)}'
              : 'Confirmed';

          visitText = _formatVisitText(nextAppt);
        }
      }

      emit(
        PatientHomeLoaded(
          patientData: patientData,
          doctorData: doctorData,
          upcomingVisitText: visitText,
          upcomingVisitStatus: visitStatus,
        ),
      );
    } catch (e) {
      emit(PatientHomeError(e.toString()));
    }
  }

  DateTime? _extractAppointmentDate(Map<String, dynamic> appt) {
    final rawDate =
        appt['appointmentDate'] ??
        appt['date'] ??
        appt['appointmentTime'] ??
        appt['time'];

    if (rawDate is Timestamp) return rawDate.toDate();
    if (rawDate is DateTime) return rawDate;
    if (rawDate is String && rawDate.trim().isNotEmpty) {
      return DateTime.tryParse(rawDate.trim());
    }
    return null;
  }

  String _formatVisitText(Map<String, dynamic> appt) {
    final parsed = appt['_parsedDate'] as DateTime?;
    final rawTime = appt['time'] ?? appt['slot'];

    if (parsed != null) {
      final datePart =
          '${parsed.year}-${parsed.month.toString().padLeft(2, '0')}-${parsed.day.toString().padLeft(2, '0')}';

      // لو الوقت متخزن في حقل منفصل (زي "10:30 AM") ومش جوه الـ Timestamp
      if (rawTime is String &&
          rawTime.trim().isNotEmpty &&
          parsed.hour == 0 &&
          parsed.minute == 0) {
        return '$datePart • ${rawTime.trim()}';
      }

      final timePart =
          '${parsed.hour.toString().padLeft(2, '0')}:${parsed.minute.toString().padLeft(2, '0')}';
      return '$datePart • $timePart';
    }

    final rawDate = appt['appointmentDate'] ?? appt['date'];
    if (rawDate != null && rawDate.toString().trim().isNotEmpty) {
      if (rawTime != null && rawTime.toString().trim().isNotEmpty) {
        return '${rawDate.toString().trim()} • ${rawTime.toString().trim()}';
      }
      return rawDate.toString().trim();
    }

    return 'Upcoming confirmed visit';
  }
}
