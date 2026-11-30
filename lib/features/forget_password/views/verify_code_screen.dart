import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../controller/cubit/verify_code_cubit.dart';
import '../controller/cubit/verify_code_state.dart';
import '../data/auth_repository.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/primary_button.dart';

class VerifyCodeScreen extends StatelessWidget {
  const VerifyCodeScreen({super.key, required this.email, this.repository});

  final String email;
  final AuthRepository? repository;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => VerifyCodeCubit(
        repository: repository ?? FirebaseAuthRepository(),
        email: email,
      ),
      child: _VerifyCodeView(email: email),
    );
  }
}

class _VerifyCodeView extends StatefulWidget {
  const _VerifyCodeView({required this.email});
  final String email;

  @override
  State<_VerifyCodeView> createState() => _VerifyCodeViewState();
}

class _VerifyCodeViewState extends State<_VerifyCodeView> {
  final _codeController = TextEditingController();

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  void _verify() {
    FocusScope.of(context).unfocus();
    context.read<VerifyCodeCubit>().verify(_codeController.text);
  }

  void _resend() {
    _codeController.clear();
    context.read<VerifyCodeCubit>().resend();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<VerifyCodeCubit, VerifyCodeState>(
      listenWhen: (prev, curr) =>
          prev.status != curr.status && curr.status == VerifyStatus.success,
      listener: (context, state) => Navigator.pushNamed(
        context,
        AppRoutes.resetPassword,
        arguments: state.resetToken!,
      ),
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                IconButton(
                  tooltip: 'Back',
                  onPressed: () => Navigator.maybePop(context),
                  icon: const Icon(Icons.arrow_back_ios_new_rounded),
                ),
                const SizedBox(height: 28),
                Text(
                  'Check your email',
                  style: AppTextStyles.headlineMedium.copyWith(fontSize: 28.sp),
                ),
                const SizedBox(height: 12),
                Text(
                  'If an account exists for ${widget.email}, a password reset link has been sent. Paste the link below '
                  'before opening it in your browser. If you already changed '
                  'your password there, return to login.',
                  style: AppTextStyles.bodyLarge,
                ),
                const SizedBox(height: 32),
                BlocBuilder<VerifyCodeCubit, VerifyCodeState>(
                  builder: (context, state) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AuthTextField(
                        controller: _codeController,
                        hint: 'Password reset link or action code',
                        keyboardType: TextInputType.url,
                        textInputAction: TextInputAction.done,
                        errorText: state.status == VerifyStatus.failure
                            ? state.errorMessage
                            : null,
                        onChanged: (_) =>
                            context.read<VerifyCodeCubit>().clearError(),
                        onSubmitted: (_) => _verify(),
                      ),
                      const SizedBox(height: 24),
                      PrimaryButton(
                        label: 'Verify Reset Link',
                        isLoading:
                            state.status == VerifyStatus.loading ||
                            state.isResending,
                        onPressed: _verify,
                      ),
                      const SizedBox(height: 20),
                      Center(
                        child: TextButton(
                          onPressed:
                              state.resendSeconds == 0 &&
                                  !state.isResending &&
                                  state.status != VerifyStatus.loading
                              ? _resend
                              : null,
                          child: Text(
                            state.isResending
                                ? 'Sending...'
                                : state.resendSeconds > 0
                                ? 'Resend email in 00:${state.resendSeconds.toString().padLeft(2, '0')}'
                                : 'Resend email',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
