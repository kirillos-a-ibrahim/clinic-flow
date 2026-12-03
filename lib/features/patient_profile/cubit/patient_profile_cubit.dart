import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../../core/constants/firebase_collections.dart';

part 'patient_profile_state.dart';

class PatientProfileCubit extends Cubit<PatientProfileState> {
  PatientProfileCubit() : super(PatientProfileInitial());

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  int currentIndex = 3;

  void changeNavIndex(int index) {
    currentIndex = index;
    emit(PatientProfileNavChangedState(currentIndex));
  }

  Future<void> getPatientProfile() async {
    emit(PatientProfileLoading());
    try {
      final user = _auth.currentUser;
      if (user == null) {
        if (isClosed) return;
        emit(PatientProfileError('User is not logged in'));
        return;
      }

      final uid = user.uid;
      final doc = await _firestore
          .collection(FirebaseCollections.patients)
          .doc(uid)
          .get();

      if (isClosed) return;
      if (!doc.exists || doc.data() == null) {
        emit(PatientProfileError('Patient profile not found'));
        return;
      }

      bool hasUnreadNotifications = false;
      try {
        final unreadSnap = await _firestore
            .collection(FirebaseCollections.notifications)
            .where('patientId', isEqualTo: uid)
            .where('isRead', isEqualTo: false)
            .limit(1)
            .get();
        hasUnreadNotifications = unreadSnap.docs.isNotEmpty;
      } catch (_) {}

      final data = doc.data()!;
      final rawDob = data['dateOfBirth'] ?? data['dob'];
      final calculatedAge = _calculateAge(rawDob);

      if (isClosed) return;
      emit(
        PatientProfileLoaded(
          patientData: data,
          age: calculatedAge,
          hasUnreadNotifications: hasUnreadNotifications,
        ),
      );
    } catch (e) {
      if (isClosed) return;
      emit(PatientProfileError(e.toString()));
    }
  }

  int? _calculateAge(dynamic dob) {
    if (dob == null) return null;

    if (dob is Timestamp) {
      return _ageFromBirthDate(dob.toDate());
    }
    if (dob is DateTime) {
      return _ageFromBirthDate(dob);
    }

    if (dob is String) {
      final text = dob.trim();
      if (text.isEmpty) return null;

      final isoMatch = RegExp(r'(\d{4})[-/](\d{1,2})[-/](\d{1,2})')
          .firstMatch(text);
      if (isoMatch != null) {
        final year = int.tryParse(isoMatch.group(1)!);
        final month = int.tryParse(isoMatch.group(2)!);
        final day = int.tryParse(isoMatch.group(3)!);
        if (year != null && month != null && day != null) {
          return _ageFromBirthDate(DateTime(year, month, day));
        }
      }

      final dmyMatch = RegExp(r'^(\d{1,2})[-/](\d{1,2})[-/](\d{4})$')
          .firstMatch(text);
      if (dmyMatch != null) {
        final day = int.tryParse(dmyMatch.group(1)!);
        final month = int.tryParse(dmyMatch.group(2)!);
        final year = int.tryParse(dmyMatch.group(3)!);
        if (year != null && month != null && day != null) {
          return _ageFromBirthDate(DateTime(year, month, day));
        }
      }

      final parsed = DateTime.tryParse(text);
      if (parsed != null) {
        return _ageFromBirthDate(parsed);
      }

      final leadingNumber = RegExp(r'^(\d{1,3})\b').firstMatch(text);
      if (leadingNumber != null) {
        return int.tryParse(leadingNumber.group(1)!);
      }
    }

    return null;
  }

  int _ageFromBirthDate(DateTime birthDate) {
    final now = DateTime.now();
    int age = now.year - birthDate.year;
    final hasHadBirthdayThisYear =
        (now.month > birthDate.month) ||
        (now.month == birthDate.month && now.day >= birthDate.day);

    if (!hasHadBirthdayThisYear) {
      age--;
    }

    return age < 0 ? 0 : age;
  }

  Future<void> signOut() async {
    try {
      try {
        await GoogleSignIn().signOut();
      } catch (_) {}
      await _auth.signOut();
      if (isClosed) return;
      emit(PatientProfileSignedOut());
    } catch (e) {
      if (isClosed) return;
      emit(PatientProfileError(e.toString()));
    }
  }
}
