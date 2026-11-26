import 'verify_code_cubit.dart';

enum VerifyStatus { idle, loading, success, failure }

class VerifyCodeState {
  const VerifyCodeState({
    this.status = VerifyStatus.idle,
    this.resendSeconds = VerifyCodeCubit.resendCooldown,
    this.isResending = false,
    this.errorMessage,
    this.resetToken,
  });

  final VerifyStatus status;
  final int resendSeconds;
  final bool isResending;
  final String? errorMessage;
  final String? resetToken;

  VerifyCodeState copyWith({
    VerifyStatus? status,
    int? resendSeconds,
    bool? isResending,
    String? errorMessage,
    String? resetToken,
    bool clearError = false,
  }) {
    return VerifyCodeState(
      status: status ?? this.status,
      resendSeconds: resendSeconds ?? this.resendSeconds,
      isResending: isResending ?? this.isResending,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      resetToken: resetToken ?? this.resetToken,
    );
  }
}
