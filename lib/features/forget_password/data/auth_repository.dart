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

class FakeAuthRepository implements AuthRepository {
  static const _delay = Duration(seconds: 1);

  @override
  Future<void> sendResetCode(String email) async {
    await Future<void>.delayed(_delay);
    if (email.contains('fail')) {
      throw const AuthException('No account found with this email');
    }
  }

  @override
  Future<String> verifyCode({
    required String email,
    required String code,
  }) async {
    await Future<void>.delayed(_delay);
    if (code != '1234') {
      throw const AuthException('Invalid code, please try again');
    }
    return 'fake-reset-token';
  }

  @override
  Future<void> resetPassword({
    required String resetToken,
    required String newPassword,
  }) async {
    await Future<void>.delayed(_delay);
  }
}