import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../../core/constants/firebase_collections.dart';

part 'doctor_profile_state.dart';

class DoctorProfileCubit extends Cubit<DoctorProfileState> {
  DoctorProfileCubit() : super(DoctorProfileInitial());

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  int currentIndex = 2;

  void changeNavIndex(int index) {
    currentIndex = index;
    emit(DoctorProfileNavChangedState(currentIndex));
  }

  Future<void> loadDoctorProfile() async {
    emit(DoctorProfileLoading());
    try {
      final user = _auth.currentUser;
      if (user == null) {
        if (isClosed) return;
        emit(DoctorProfileError('User is not logged in'));
        return;
      }

      final doc = await _firestore
          .collection(FirebaseCollections.doctors)
          .doc(user.uid)
          .get();

      if (isClosed) return;
      if (!doc.exists || doc.data() == null) {
        emit(DoctorProfileError('Doctor profile not found'));
        return;
      }

      emit(DoctorProfileLoaded(doc.data()!));
    } catch (e) {
      if (isClosed) return;
      emit(DoctorProfileError(e.toString()));
    }
  }

  Future<void> signOut() async {
    try {
      try {
        await GoogleSignIn().signOut();
      } catch (_) {}
      await _auth.signOut();
      if (isClosed) return;
      emit(DoctorProfileSignedOut());
    } catch (e) {
      if (isClosed) return;
      emit(DoctorProfileError(e.toString()));
    }
  }
}
