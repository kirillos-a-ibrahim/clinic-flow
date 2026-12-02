import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/validators.dart';
import '../../data/auth_repository.dart';
import 'set_new_password_state.dart';

class SetNewPasswordCubit extends Cubit<SetNewPasswordState> {
  SetNewPasswordCubit({required this._repository, required this._resetToken})
    : super(const SetNewPasswordState());

  final AuthRepository _repository;
  final String _resetToken;

  void toggleObscurePassword() =>
      emit(state.copyWith(obscurePassword: !state.obscurePassword));

  void toggleObscureConfirm() =>
      emit(state.copyWith(obscureConfirm: !state.obscureConfirm));

  void clearErrors() {
    if (state.passwordError != null || state.confirmError != null) {
      emit(state.copyWith(replaceErrors: true));
    }
  }

  Future<void> submit({
    required String password,
    required String confirm,
  }) async {
    if (state.status == SetNewPasswordStatus.loading) return;

    final passwordError = AppValidators.validatePassword(password);
    final confirmError = AppValidators.validateConfirmPassword(
      confirm,
      password,
    );

    if (passwordError != null || confirmError != null) {
      emit(
        state.copyWith(
          status: SetNewPasswordStatus.initial,
          passwordError: passwordError,
          confirmError: confirmError,
          replaceErrors: true,
        ),
      );
      return;
    }

    emit(
      state.copyWith(status: SetNewPasswordStatus.loading, replaceErrors: true),
    );
    try {
      await _repository.resetPassword(
        resetToken: _resetToken,
        newPassword: password,
      );
      if (isClosed) return;
      emit(state.copyWith(status: SetNewPasswordStatus.success));
    } on AuthException catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: SetNewPasswordStatus.failure,
          errorMessage: e.message,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: SetNewPasswordStatus.failure,
          errorMessage: 'Something went wrong, try again',
        ),
      );
    }
  }
}
