import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/firebase_collections.dart';
import '../../../core/routing/app_routes.dart';

part 'splash_state.dart';

class SplashCubit extends Cubit<SplashState> {
  SplashCubit() : super(SplashInitial()) {
    _startSplashTimer();
  }

  Future<void> _startSplashTimer() async {
    await Future.delayed(const Duration(seconds: 3));
    if (isClosed) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      emit(SplashNavigateState(AppRoutes.welcome));
      return;
    }

    try {
      final firestore = FirebaseFirestore.instance;
      final doctorDoc = await firestore
          .collection(FirebaseCollections.doctors)
          .doc(user.uid)
          .get();

      if (isClosed) return;
      if (doctorDoc.exists) {
        emit(SplashNavigateState(AppRoutes.doctorMainLayout));
        return;
      }

      final patientDoc = await firestore
          .collection(FirebaseCollections.patients)
          .doc(user.uid)
          .get();

      if (isClosed) return;
      if (patientDoc.exists) {
        emit(SplashNavigateState(AppRoutes.patientHome));
        return;
      }

      await FirebaseAuth.instance.signOut();
      if (isClosed) return;
      emit(SplashNavigateState(AppRoutes.welcome));
    } catch (_) {
      if (isClosed) return;
      emit(SplashNavigateState(AppRoutes.welcome));
    }
  }
}
