import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../controller/cubit/verify_code_cubit.dart';
import '../controller/cubit/verify_code_state.dart';
import '../data/auth_repository.dart';
import '../widgets/primary_button.dart';

class VerifyCodeScreen extends StatelessWidget {
  const VerifyCodeScreen({super.key, required this.email});

  final String email;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          VerifyCodeCubit(repository: FirebaseAuthRepository(), email: email),
      child: _CheckEmailView(email: email),
    );
  }
}

class _CheckEmailView extends StatelessWidget {
  const _CheckEmailView({required this.email});

  final String email;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),

              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back_ios_new_rounded),
              ),

              const SizedBox(height: 32),

              Center(
                child: Icon(
                  Icons.mark_email_read_outlined,
                  size: 85.sp,
                  color: AppColors.primaryMedium,
                ),
              ),

              const SizedBox(height: 32),

              Text(
                'Check your email',
                style: AppTextStyles.headlineMedium.copyWith(fontSize: 28.sp),
              ),

              const SizedBox(height: 12),

              Text(
                'If an account exists for this email, '
                'you will receive a password reset link.',
                style: AppTextStyles.bodyLarge,
              ),

              const SizedBox(height: 12),

              Text(
                email,
                style: AppTextStyles.bodyLarge.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),

              const SizedBox(height: 16),

              Text(
                'Open the link in your email to create '
                'a new password, then return to login.',
                style: AppTextStyles.bodyLarge,
              ),

              const SizedBox(height: 32),

              PrimaryButton(
                label: 'Back to Login',
                onPressed: () => Navigator.pop(context),
              ),

              const SizedBox(height: 20),

              BlocBuilder<VerifyCodeCubit, VerifyCodeState>(
                builder: (context, state) {
                  final canResend =
                      state.resendSeconds == 0 && !state.isResending;

                  return Column(
                    children: [
                      if (state.errorMessage != null)
                        Text(
                          state.errorMessage!,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.error,
                          ),
                        ),

                      TextButton(
                        onPressed: canResend
                            ? () => context.read<VerifyCodeCubit>().resend()
                            : null,
                        child: Text(
                          state.isResending
                              ? 'Sending...'
                              : canResend
                              ? 'Resend Link'
                              : 'Resend in ${state.resendSeconds}s',
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
