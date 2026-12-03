import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../core/constants/firebase_collections.dart';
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
      final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text,
      );

      final uid = credential.user!.uid;
      final firestore = FirebaseFirestore.instance;
      final doctorDoc = await firestore
          .collection(FirebaseCollections.doctors)
          .doc(uid)
          .get();

      if (isClosed) return;
      if (doctorDoc.exists) {
        emit(WelcomeLoginSuccessState(true));
        return;
      }

      final patientDoc = await firestore
          .collection(FirebaseCollections.patients)
          .doc(uid)
          .get();

      if (isClosed) return;
      if (patientDoc.exists) {
        emit(WelcomeLoginSuccessState(false));
        return;
      }

      await FirebaseAuth.instance.signOut();
      if (isClosed) return;
      emit(
        WelcomeErrorState(
          'No account profile found. Please register a new account.',
        ),
      );
    } on FirebaseAuthException catch (e) {
      String message = 'Login failed, please try again.';
      if (e.code == 'user-not-found' ||
          e.code == 'wrong-password' ||
          e.code == 'invalid-credential') {
        message = 'Incorrect email or password.';
      } else if (e.code == 'invalid-email') {
        message = 'Please enter a valid email.';
      }
      if (!isClosed) emit(WelcomeErrorState(message));
    } catch (e) {
      debugPrint('Login error: $e');
      if (!isClosed) {
        emit(WelcomeErrorState('Something went wrong, check your connection.'));
      }
    }
  }

  Future<void> signInWithGoogle() async {
    emit(WelcomeLoadingState());

    try {
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();

      if (googleUser == null) {
        if (!isClosed) emit(WelcomeInitial());
        return;
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential =
          await FirebaseAuth.instance.signInWithCredential(credential);

      final user = userCredential.user;
      if (user == null) {
        if (!isClosed) {
          emit(WelcomeErrorState('Google sign-in failed, please try again.'));
        }
        return;
      }

      final firestore = FirebaseFirestore.instance;
      final doctorDoc = await firestore
          .collection(FirebaseCollections.doctors)
          .doc(user.uid)
          .get();

      if (isClosed) return;
      if (doctorDoc.exists) {
        emit(WelcomeLoginSuccessState(true));
        return;
      }

      final patientRef =
          firestore.collection(FirebaseCollections.patients).doc(user.uid);
      final patientDoc = await patientRef.get();

      if (isClosed) return;
      if (patientDoc.exists) {
        emit(WelcomeLoginSuccessState(false));
        return;
      }

      await patientRef.set({
        'uid': user.uid,
        'role': 'patient',
        'fullName':
            (user.displayName != null && user.displayName!.trim().isNotEmpty)
                ? user.displayName!.trim()
                : 'Patient',
        'email': user.email ?? '',
        'photoUrl': user.photoURL ?? '',
        'dateOfBirth': '',
        'phoneNumber': '',
        'bloodGroup': '',
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!isClosed) {
        emit(WelcomeLoginSuccessState(false));
      }
    } on FirebaseAuthException catch (e) {
      debugPrint('Google sign-in FirebaseAuthException: ${e.code} - ${e.message}');
      if (!isClosed) {
        emit(
          WelcomeErrorState(
            e.message ?? 'Google sign-in failed, please try again.',
          ),
        );
      }
    } on PlatformException catch (e) {
      debugPrint('Google sign-in PlatformException: ${e.code} - ${e.message}');
      if (!isClosed) {
        emit(
          WelcomeErrorState(
            'Google sign-in failed (${e.code}). Please try again.',
          ),
        );
      }
    } catch (e) {
      debugPrint('Google sign-in error: $e');
      if (!isClosed) {
        emit(
          WelcomeErrorState(
            'Something went wrong with Google sign-in, check your connection.',
          ),
        );
      }
    }
  }

  @override
  Future<void> close() {
    emailController.dispose();
    passwordController.dispose();
    return super.close();
  }
}
