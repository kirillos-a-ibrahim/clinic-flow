import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../controller/cubit/verify_code_cubit.dart';
import '../controller/cubit/verify_code_state.dart';
import '../data/auth_repository.dart';
import '../widgets/otp_input.dart';
import '../widgets/primary_button.dart';

class VerifyCodeScreen extends StatelessWidget {
  const VerifyCodeScreen({super.key, required this.email});

  final String email;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          VerifyCodeCubit(repository: FakeAuthRepository(), email: email),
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
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _codeController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _verify() {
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
      listener: (context, state) {
        Navigator.pushNamed(
          context,
          AppRoutes.resetPassword,
          arguments: state.resetToken!,
        );
      },
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 64),
                Text(
                  'Check your email',
                  style: AppTextStyles.headlineMedium.copyWith(fontSize: 28.sp),
                ),
                const SizedBox(height: 12),
                Text.rich(
                  TextSpan(
                    style: AppTextStyles.bodyLarge,
                    children: [
                      const TextSpan(text: 'We sent a reset link to '),
                      TextSpan(
                        text: _maskEmail(widget.email),
                        style: AppTextStyles.bodyLarge.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const TextSpan(
                        text:
                            ' enter ${VerifyCodeCubit.codeLength} digit code that mentioned in the email',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                BlocBuilder<VerifyCodeCubit, VerifyCodeState>(
                  builder: (context, state) {
                    final hasError =
                        state.status == VerifyStatus.failure &&
                        state.errorMessage != null;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        OtpInput(
                          controller: _codeController,
                          focusNode: _focusNode,
                          length: VerifyCodeCubit.codeLength,
                          hasError: hasError,
                          onChanged: (_) =>
                              context.read<VerifyCodeCubit>().clearError(),
                        ),
                        if (hasError) ...[
                          const SizedBox(height: 12),
                          Text(
                            state.errorMessage!,
                            style: AppTextStyles.bodySmall.copyWith(
                              fontSize: 12.sp,
                              color: AppColors.error,
                            ),
                          ),
                        ],
                        const SizedBox(height: 24),
                        PrimaryButton(
                          label: 'Verify Code',
                          isLoading: state.status == VerifyStatus.loading,
                          onPressed: _verify,
                        ),
                        const SizedBox(height: 20),
                        _ResendRow(state: state, onResend: _resend),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ResendRow extends StatelessWidget {
  const _ResendRow({required this.state, required this.onResend});

  final VerifyCodeState state;
  final VoidCallback onResend;

  String _format(int seconds) => '00:${seconds.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final canResend = state.resendSeconds == 0 && !state.isResending;
    final base = AppTextStyles.bodyMedium.copyWith(
      fontSize: 13.sp,
      color: AppColors.textSecondary,
    );

    final actionLabel = canResend
        ? 'Resend'
        : (state.isResending
              ? 'Sending...'
              : 'Resend in ${_format(state.resendSeconds)}');

    return Center(
      child: Wrap(
        alignment: WrapAlignment.center,
        children: [
          Text("Didn't receive the code? ", style: base),
          GestureDetector(
            onTap: canResend ? onResend : null,
            child: Text(
              actionLabel,
              style: base.copyWith(
                color: canResend
                    ? AppColors.primaryMedium
                    : AppColors.textSecondary,
                fontWeight: canResend ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _maskEmail(String email) {
  final at = email.indexOf('@');
  if (at < 0) return email;
  final local = email.substring(0, at);
  final domain = email.substring(at + 1);
  final dot = domain.lastIndexOf('.');
  if (dot <= 6) return email;
  return '$local@${domain.substring(0, 6)}...${domain.substring(dot + 1)}';
}
