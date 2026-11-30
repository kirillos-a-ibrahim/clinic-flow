import '../../../core/services/app_firebase.dart';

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
  FirebaseAuthRepository({this._auth});

  final FirebaseAuth? _auth;
  FirebaseAuth get _firebase => _auth ?? AppFirebase.auth;

  // Firebase emails an action link, not a four-digit OTP. Accept the link or
  // its opaque oobCode without changing the team's Firebase email template.
  static String actionCode(String input) {
    final value = input.trim();
    final uri = Uri.tryParse(value);
    if (uri != null && uri.hasScheme) {
      if (uri.scheme != 'https' && uri.scheme != 'http') {
        throw const AuthException('Please paste a valid password reset link.');
      }
      if (uri.queryParameters['mode'] != 'resetPassword') {
        throw const AuthException('This is not a password reset link.');
      }
      final code = uri.queryParameters['oobCode'];
      if (code == null || code.trim().isEmpty) {
        throw const AuthException('The reset link is missing its action code.');
      }
      return code;
    }
    if (value.isEmpty ||
        value.contains(RegExp(r'\s')) ||
        value.contains('/') ||
        value.contains('?')) {
      throw const AuthException('Paste the reset link or its action code.');
    }
    return value;
  }

  @override
  Future<void> sendResetCode(String email) async {
    try {
      await _firebase.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (error) {
      // Preserve Firebase's account-enumeration protection.
      if (error.code == 'user-not-found') return;
      throw AuthException(_message(error));
    }
  }

  @override
  Future<String> verifyCode({
    required String email,
    required String code,
  }) async {
    final token = actionCode(code);
    try {
      final resetEmail = await _firebase.verifyPasswordResetCode(token);
      if (resetEmail.toLowerCase() != email.trim().toLowerCase()) {
        throw const AuthException('This reset link belongs to another email.');
      }
      return token;
    } on FirebaseAuthException catch (error) {
      throw AuthException(_message(error));
    }
  }

  @override
  Future<void> resetPassword({
    required String resetToken,
    required String newPassword,
  }) async {
    try {
      await _firebase.confirmPasswordReset(
        code: actionCode(resetToken),
        newPassword: newPassword,
      );
    } on FirebaseAuthException catch (error) {
      throw AuthException(_message(error));
    }
  }

  static String _message(FirebaseAuthException error) => switch (error.code) {
    'expired-action-code' => 'This reset link has expired. Request a new one.',
    'invalid-action-code' =>
      'This reset link is invalid or has already been used.',
    'invalid-email' => 'Please enter a valid email address.',
    'weak-password' => 'Choose a stronger password.',
    'too-many-requests' => 'Too many requests. Please try again later.',
    'network-request-failed' => 'Check your connection and try again.',
    'user-disabled' => 'This account is disabled. Contact your clinic.',
    _ => 'Password reset failed. Please try again.',
  };
}
