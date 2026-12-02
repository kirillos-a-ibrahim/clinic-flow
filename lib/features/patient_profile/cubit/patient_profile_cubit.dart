import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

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
        emit(PatientProfileError('User is not logged in'));
        return;
      }

      final uid = user.uid;
      final doc = await _firestore
          .collection(FirebaseCollections.patients)
          .doc(uid)
          .get();

      if (!doc.exists || doc.data() == null) {
        emit(PatientProfileError('Patient profile not found'));
        return;
      }

      final data = doc.data()!;
      final rawDob = data['dateOfBirth'] ?? data['dob'];
      final calculatedAge = _calculateAge(rawDob);

      emit(PatientProfileLoaded(patientData: data, age: calculatedAge));
    } catch (e) {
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

      // 1) لو فيه تاريخ بصيغة YYYY-MM-DD أو YYYY/MM/DD (سواء لوحده أو جوه نص زي "22 years (2004-10-01)")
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

      // 2) لو التاريخ بصيغة D-M-YYYY أو DD-MM-YYYY (زي "1-10-2004")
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

      // 3) محاولة parse مباشرة
      final parsed = DateTime.tryParse(text);
      if (parsed != null) {
        return _ageFromBirthDate(parsed);
      }

      // 4) fallback لو النص يبدأ برقم عمر زي "22 years..."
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
      await _auth.signOut();
      emit(PatientProfileSignedOut());
    } catch (e) {
      emit(PatientProfileError(e.toString()));
    }
  }
}
