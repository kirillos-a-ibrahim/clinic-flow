enum SetNewPasswordStatus { initial, loading, success, failure }

class SetNewPasswordState {
  const SetNewPasswordState({
    this.status = SetNewPasswordStatus.initial,
    this.obscurePassword = true,
    this.obscureConfirm = true,
    this.passwordError,
    this.confirmError,
    this.errorMessage,
  });

  final SetNewPasswordStatus status;
  final bool obscurePassword;
  final bool obscureConfirm;
  final String? passwordError;
  final String? confirmError;
  final String? errorMessage;

  SetNewPasswordState copyWith({
    SetNewPasswordStatus? status,
    bool? obscurePassword,
    bool? obscureConfirm,
    String? passwordError,
    String? confirmError,
    String? errorMessage,
    bool replaceErrors = false,
  }) {
    return SetNewPasswordState(
      status: status ?? this.status,
      obscurePassword: obscurePassword ?? this.obscurePassword,
      obscureConfirm: obscureConfirm ?? this.obscureConfirm,
      passwordError: replaceErrors
          ? passwordError
          : (passwordError ?? this.passwordError),
      confirmError: replaceErrors
          ? confirmError
          : (confirmError ?? this.confirmError),
      errorMessage: replaceErrors
          ? errorMessage
          : (errorMessage ?? this.errorMessage),
    );
  }
}
