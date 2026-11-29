import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/routing/app_routes.dart';

part 'splash_state.dart';

class SplashCubit extends Cubit<SplashState> {
  SplashCubit() : super(SplashInitial()) {
    _startSplashTimer();
  }

  void _startSplashTimer() async {
    await Future.delayed(const Duration(seconds: 3));

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      emit(SplashNavigateState(AppRoutes.welcome));
      return;
    }

    try {
      final doctorDoc = await FirebaseFirestore.instance
          .collection('doctors')
          .doc(user.uid)
          .get();

      if (doctorDoc.exists) {
        emit(SplashNavigateState(AppRoutes.doctorMainLayout));
      } else {
        emit(SplashNavigateState(AppRoutes.patientHome));
      }
    } catch (_) {
      emit(SplashNavigateState(AppRoutes.welcome));
    }
  }
}