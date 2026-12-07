import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../controller/cubit/set_new_password_cubit.dart';
import '../controller/cubit/set_new_password_state.dart';
import '../data/auth_repository.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/primary_button.dart';

class SetNewPasswordScreen extends StatelessWidget {
  const SetNewPasswordScreen({super.key, required this.resetToken});

  final String resetToken;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SetNewPasswordCubit(
        repository: FirebaseAuthRepository(),
        resetToken: resetToken,
      ),
      child: const _SetNewPasswordView(),
    );
  }
}

class _SetNewPasswordView extends StatefulWidget {
  const _SetNewPasswordView();

  @override
  State<_SetNewPasswordView> createState() => _SetNewPasswordViewState();
}

class _SetNewPasswordViewState extends State<_SetNewPasswordView> {
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    context.read<SetNewPasswordCubit>().submit(
      password: _passwordController.text,
      confirm: _confirmController.text,
    );
  }

  Widget _eyeButton({required bool obscured, required VoidCallback onTap}) {
    return IconButton(
      onPressed: onTap,
      icon: Icon(
        obscured ? Icons.visibility_off_outlined : Icons.visibility_outlined,
        color: AppColors.textSecondary,
        size: 20,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SetNewPasswordCubit, SetNewPasswordState>(
      listenWhen: (prev, curr) => prev.status != curr.status,
      listener: (context, state) {
        if (state.status == SetNewPasswordStatus.success) {
          Navigator.pushNamedAndRemoveUntil(
            context,
            AppRoutes.passwordChanged,
            (route) => route.isFirst,
          );
        } else if (state.status == SetNewPasswordStatus.failure &&
            state.errorMessage != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.errorMessage!)));
        }
      },
      builder: (context, state) {
        final cubit = context.read<SetNewPasswordCubit>();

        return Scaffold(
          backgroundColor: AppColors.scaffoldBackground,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  const _CircleBackButton(),
                  const SizedBox(height: 28),
                  Text(
                    'Set a new password',
                    style: AppTextStyles.headlineMedium.copyWith(
                      fontSize: 28.sp,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Create a new password. Ensure it differs from previous ones for security',
                    style: AppTextStyles.bodyLarge,
                  ),
                  const SizedBox(height: 32),
                  AuthTextField(
                    controller: _passwordController,
                    hint: 'Password',
                    obscureText: state.obscurePassword,
                    errorText: state.passwordError,
                    textInputAction: TextInputAction.next,
                    onChanged: (_) => cubit.clearErrors(),
                    suffixIcon: _eyeButton(
                      obscured: state.obscurePassword,
                      onTap: cubit.toggleObscurePassword,
                    ),
                  ),
                  const SizedBox(height: 16),
                  AuthTextField(
                    controller: _confirmController,
                    hint: 'Confirm Password',
                    obscureText: state.obscureConfirm,
                    errorText: state.confirmError,
                    textInputAction: TextInputAction.done,
                    onChanged: (_) => cubit.clearErrors(),
                    onSubmitted: (_) => _submit(),
                    suffixIcon: _eyeButton(
                      obscured: state.obscureConfirm,
                      onTap: cubit.toggleObscureConfirm,
                    ),
                  ),
                  const SizedBox(height: 24),
                  PrimaryButton(
                    label: 'Update Password',
                    isLoading: state.status == SetNewPasswordStatus.loading,
                    onPressed: _submit,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CircleBackButton extends StatelessWidget {
  const _CircleBackButton();

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceWhite,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => Navigator.of(context).maybePop(),
        child: const SizedBox(
          width: 44,
          height: 44,
          child: Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 18,
            color: AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
