import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/validators.dart';
import '../../data/auth_repository.dart';
import 'forgot_password_state.dart';

class ForgotPasswordCubit extends Cubit<ForgotPasswordState> {
  ForgotPasswordCubit(this._repository) : super(const ForgotPasswordInitial());

  final AuthRepository _repository;

  Future<void> submit(String rawEmail) async {
    if (state is ForgotPasswordLoading) return;

    final email = rawEmail.trim();

    final error = AppValidators.validateEmail(email);

    if (error != null) {
      emit(ForgotPasswordFailure(error));
      return;
    }

    emit(const ForgotPasswordLoading());

    try {
      await _repository.sendResetCode(email);

      if (isClosed) return;

      emit(ForgotPasswordSuccess(email));
    } on AuthException catch (e) {
      if (isClosed) return;

      emit(ForgotPasswordFailure(e.message));
    } catch (_) {
      if (isClosed) return;

      emit(const ForgotPasswordFailure('Something went wrong, try again'));
    }
  }

  void clearError() {
    if (state is ForgotPasswordFailure) {
      emit(const ForgotPasswordInitial());
    }
  }
}
