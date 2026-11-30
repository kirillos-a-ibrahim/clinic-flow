import '../../../core/services/app_firebase.dart';
import '../../../core/constants/firebase_collections.dart';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../core/utils/validators.dart';

part 'welcome_state.dart';

class WelcomeCubit extends Cubit<WelcomeState> {
  WelcomeCubit() : super(WelcomeInitial());

  bool isValidInput = false;
  bool isPasswordObscured = true;
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  void togglePasswordVisibility() {
    isPasswordObscured = !isPasswordObscured;
    emit(WelcomePasswordVisibilityState(isPasswordObscured));
  }

  void validateEmailInput(String value) {
    isValidInput = AppValidators.validateEmail(value) == null;
    emit(WelcomeInputValidationState(isValidInput));
  }

  Future<void> login() async {
    if (!formKey.currentState!.validate()) return;

    emit(WelcomeLoadingState());

    try {
      final credential = await AppFirebase.auth.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text,
      );

      final uid = credential.user!.uid;
      final doctorDoc = await AppFirebase.firestore
          .collection(FirebaseCollections.doctors)
          .doc(uid)
          .get();

      emit(WelcomeLoginSuccessState(doctorDoc.exists));
    } on FirebaseAuthException catch (e) {
      String message = 'Login failed, please try again.';
      if (e.code == 'user-not-found' ||
          e.code == 'wrong-password' ||
          e.code == 'invalid-credential') {
        message = 'Incorrect email or password.';
      } else if (e.code == 'invalid-email') {
        message = 'Please enter a valid email.';
      }
      emit(WelcomeErrorState(message));
    } catch (_) {
      emit(WelcomeErrorState('Something went wrong, check your connection.'));
    }
  }

  Future<void> signInWithGoogle() async {
    emit(WelcomeLoadingState());

    try {
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();

      if (googleUser == null) {
        emit(WelcomeInitial());
        return;
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential = await AppFirebase.auth
          .signInWithCredential(credential);

      final uid = userCredential.user!.uid;
      final firestore = AppFirebase.firestore;

      final doctorDoc = await firestore
          .collection(FirebaseCollections.doctors)
          .doc(uid)
          .get();
      if (doctorDoc.exists) {
        emit(WelcomeLoginSuccessState(true));
        return;
      }

      final patientDoc = await firestore
          .collection(FirebaseCollections.patients)
          .doc(uid)
          .get();
      if (patientDoc.exists) {
        emit(WelcomeLoginSuccessState(false));
        return;
      }

      final user = userCredential.user;
      if (user != null) {
        try {
          await user.delete();
        } catch (_) {
          await AppFirebase.auth.signOut();
        }
      }

      await GoogleSignIn().signOut();
      emit(
        WelcomeErrorState(
          'No account found for this Google email. Please create an account first.',
        ),
      );
    } on FirebaseAuthException catch (e) {
      emit(
        WelcomeErrorState(
          e.message ?? 'Google sign-in failed, please try again.',
        ),
      );
    } catch (_) {
      emit(
        WelcomeErrorState(
          'Something went wrong with Google sign-in, check your connection.',
        ),
      );
    }
  }

  @override
  Future<void> close() {
    emailController.dispose();
    passwordController.dispose();
    return super.close();
  }
}
