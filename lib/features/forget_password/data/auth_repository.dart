import 'package:firebase_auth/firebase_auth.dart';

class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

abstract class AuthRepository {
  Future<void> sendResetCode(String email);

  Future<String> verifyCode({required String email, required String code});

  Future<void> resetPassword({
    required String resetToken,
    required String newPassword,
  });
}

class FirebaseAuthRepository implements AuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  Future<void> sendResetCode(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'invalid-email':
          throw const AuthException('Please enter a valid email address');

        case 'too-many-requests':
          throw const AuthException(
            'Too many requests. Please try again later',
          );

        case 'network-request-failed':
          throw const AuthException('Please check your internet connection');

        default:
          throw const AuthException(
            'Unable to send reset link. Please try again',
          );
      }
    }
  }

  @override
  Future<String> verifyCode({
    required String email,
    required String code,
  }) async {
    throw const AuthException('OTP verification is no longer supported');
  }

  @override
  Future<void> resetPassword({
    required String resetToken,
    required String newPassword,
  }) async {
    throw const AuthException(
      'Please reset your password using the email link',
    );
  }
}
