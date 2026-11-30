import 'dart:async';

import 'verify_code_state.dart';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/auth_repository.dart';

class VerifyCodeCubit extends Cubit<VerifyCodeState> {
  VerifyCodeCubit({required this._repository, required this.email})
    : super(VerifyCodeState()) {
    _startCooldown();
  }

  static const int resendCooldown = 30;

  final AuthRepository _repository;
  final String email;
  Timer? _timer;

  void _startCooldown() {
    _timer?.cancel();
    emit(state.copyWith(resendSeconds: resendCooldown));
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final next = state.resendSeconds - 1;
      if (next <= 0) timer.cancel();
      emit(state.copyWith(resendSeconds: next < 0 ? 0 : next));
    });
  }

  Future<void> verify(String code) async {
    if (state.status == VerifyStatus.loading || state.isResending) return;

    if (code.trim().isEmpty) {
      emit(
        state.copyWith(
          status: VerifyStatus.failure,
          errorMessage: 'Paste the password reset link from your email',
        ),
      );
      return;
    }

    emit(state.copyWith(status: VerifyStatus.loading, clearError: true));
    try {
      final token = await _repository.verifyCode(email: email, code: code);
      if (isClosed) return;
      emit(state.copyWith(status: VerifyStatus.success, resetToken: token));
    } on AuthException catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(status: VerifyStatus.failure, errorMessage: e.message),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: VerifyStatus.failure,
          errorMessage: 'Something went wrong, try again',
        ),
      );
    }
  }

  Future<void> resend() async {
    if (state.resendSeconds > 0 ||
        state.isResending ||
        state.status == VerifyStatus.loading) {
      return;
    }

    emit(
      state.copyWith(
        isResending: true,
        status: VerifyStatus.idle,
        clearError: true,
      ),
    );
    try {
      await _repository.sendResetCode(email);
      if (isClosed) return;
      emit(state.copyWith(isResending: false));
      _startCooldown();
    } on AuthException catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          isResending: false,
          status: VerifyStatus.failure,
          errorMessage: e.message,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          isResending: false,
          status: VerifyStatus.failure,
          errorMessage: 'Could not resend the code',
        ),
      );
    }
  }

  void clearError() {
    if (state.status == VerifyStatus.failure) {
      emit(state.copyWith(status: VerifyStatus.idle, clearError: true));
    }
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
