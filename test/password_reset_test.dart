import 'dart:async';

import 'package:clinicflow/features/forget_password/controller/cubit/forgot_password_cubit.dart';
import 'package:clinicflow/features/forget_password/controller/cubit/forgot_password_state.dart';
import 'package:clinicflow/features/forget_password/controller/cubit/set_new_password_cubit.dart';
import 'package:clinicflow/features/forget_password/controller/cubit/set_new_password_state.dart';
import 'package:clinicflow/features/forget_password/controller/cubit/verify_code_cubit.dart';
import 'package:clinicflow/features/forget_password/controller/cubit/verify_code_state.dart';
import 'package:clinicflow/features/forget_password/data/auth_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';

// SDK test double only. The application's repository always uses Firebase Auth.
class RecordingFirebaseAuth extends Fake implements FirebaseAuth {
  String? sentEmail;
  String? verifiedCode;
  String? confirmedCode;
  String? confirmedPassword;
  String resetEmail = 'patient@example.com';
  FirebaseAuthException? failure;
  Completer<void>? sendCompletion;
  int sends = 0;

  @override
  Future<void> sendPasswordResetEmail({
    required String email,
    ActionCodeSettings? actionCodeSettings,
  }) async {
    sends++;
    sentEmail = email;
    if (sendCompletion != null) await sendCompletion!.future;
    if (failure != null) throw failure!;
  }

  @override
  Future<String> verifyPasswordResetCode(String code) async {
    verifiedCode = code;
    if (failure != null) throw failure!;
    return resetEmail;
  }

  @override
  Future<void> confirmPasswordReset({
    required String code,
    required String newPassword,
  }) async {
    confirmedCode = code;
    confirmedPassword = newPassword;
    if (failure != null) throw failure!;
  }
}

void main() {
  late RecordingFirebaseAuth sdk;
  late FirebaseAuthRepository repository;

  setUp(() {
    sdk = RecordingFirebaseAuth();
    repository = FirebaseAuthRepository(auth: sdk);
  });

  test(
    'sends a real SDK password-reset email request with trimmed address',
    () async {
      await repository.sendResetCode(' patient@example.com ');
      expect(sdk.sentEmail, 'patient@example.com');
    },
  );

  test('extracts and decodes the Firebase action code from a reset link', () {
    expect(
      FirebaseAuthRepository.actionCode(
        'https://example.firebaseapp.com/__/auth/action?mode=resetPassword&oobCode=opaque%2Btoken',
      ),
      'opaque+token',
    );
  });

  test('rejects missing tokens, unrelated actions, and unsupported links', () {
    for (final value in [
      '',
      ' ',
      'not a token',
      'https://example.com/?mode=verifyEmail&oobCode=token',
      'https://example.com/?mode=resetPassword',
      'file:///reset?mode=resetPassword&oobCode=token',
    ]) {
      expect(
        () => FirebaseAuthRepository.actionCode(value),
        throwsA(isA<AuthException>()),
        reason: value,
      );
    }
  });

  test(
    'verifies the code with Firebase and matches the requested account',
    () async {
      final token = await repository.verifyCode(
        email: ' PATIENT@example.com ',
        code: 'opaque-token',
      );
      expect(token, 'opaque-token');
      expect(sdk.verifiedCode, 'opaque-token');
    },
  );

  test('rejects a valid token belonging to a different email', () async {
    await expectLater(
      repository.verifyCode(email: 'other@example.com', code: 'opaque-token'),
      throwsA(isA<AuthException>()),
    );
  });

  test('maps expired and consumed action-code errors', () async {
    for (final code in ['expired-action-code', 'invalid-action-code']) {
      sdk.failure = FirebaseAuthException(code: code);
      await expectLater(
        repository.verifyCode(
          email: 'patient@example.com',
          code: 'opaque-token',
        ),
        throwsA(isA<AuthException>()),
      );
    }
  });

  test(
    'confirms a reset through the SDK with the verified code and password',
    () async {
      await repository.resetPassword(
        resetToken: 'opaque-token',
        newPassword: 'newPassword42',
      );
      expect(sdk.confirmedCode, 'opaque-token');
      expect(sdk.confirmedPassword, 'newPassword42');
    },
  );

  test('does not disclose whether an email is registered', () async {
    sdk.failure = FirebaseAuthException(code: 'user-not-found');
    await repository.sendResetCode('patient@example.com');
  });

  test('surfaces network errors instead of reporting success', () async {
    sdk.failure = FirebaseAuthException(code: 'network-request-failed');
    await expectLater(
      repository.sendResetCode('patient@example.com'),
      throwsA(isA<AuthException>()),
    );
  });

  test(
    'forgot password rejects invalid input without invoking Firebase',
    () async {
      final cubit = ForgotPasswordCubit(repository);
      addTearDown(cubit.close);
      await cubit.submit('invalid');
      expect(cubit.state, isA<ForgotPasswordFailure>());
      expect(sdk.sends, 0);
    },
  );

  test('forgot password prevents duplicate requests and tolerates leaving the screen', () async {
    sdk.sendCompletion = Completer<void>();
    final cubit = ForgotPasswordCubit(repository);
    final pending = cubit.submit('patient@example.com');
    await cubit.submit('patient@example.com');
    expect(sdk.sends, 1);
    await cubit.close();
    sdk.sendCompletion!.complete();
    await pending;
  });

  test('reset form checks confirmation before calling Firebase', () async {
    final cubit = SetNewPasswordCubit(
      repository: repository,
      resetToken: 'opaque-token',
    );
    addTearDown(cubit.close);
    await cubit.submit(password: 'newPassword42', confirm: 'different');
    expect(cubit.state.status, SetNewPasswordStatus.initial);
    expect(cubit.state.confirmError, isNotNull);
    expect(sdk.confirmedCode, isNull);
    await cubit.submit(password: 'newPassword42', confirm: 'newPassword42');
    expect(cubit.state.status, SetNewPasswordStatus.success);
  });

  testWidgets(
    'link verification and resend cooldown use Firebase with no magic OTP',
    (tester) async {
      final cubit = VerifyCodeCubit(
        repository: repository,
        email: 'patient@example.com',
      );
      await cubit.resend();
      expect(sdk.sends, 0);
      await cubit.verify('');
      expect(cubit.state.status, VerifyStatus.failure);
      await tester.pump(const Duration(seconds: 30));
      await cubit.resend();
      expect(sdk.sends, 1);
      expect(cubit.state.resendSeconds, 30);
      await cubit.verify('opaque-token');
      expect(cubit.state.status, VerifyStatus.success);
      expect(cubit.state.resetToken, 'opaque-token');
      // Widget-test invariants run before addTearDown; dispose the screen's
      // Cubit here so its real cooldown timer is cancelled before that check.
      final closing = cubit.close();
      await tester.pump();
      await closing;
    },
  );
}
