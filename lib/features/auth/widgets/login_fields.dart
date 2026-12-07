import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/validators.dart';
import '../cubit/welcome_cubit.dart';

class LoginFields extends StatelessWidget {
  final WelcomeCubit cubit;

  const LoginFields({super.key, required this.cubit});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Email',
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 8.h),
        TextFormField(
          controller: cubit.emailController,
          keyboardType: TextInputType.emailAddress,
          validator: AppValidators.validateEmail,
          onChanged: cubit.validateEmailInput,
          decoration: InputDecoration(
            hintText: 'ahmed@gmail.com',
            hintStyle: AppTextStyles.bodyLarge.copyWith(
              color: AppColors.textMuted,
            ),
            prefixIcon: Icon(
              Icons.email_outlined,
              size: 20.sp,
              color: AppColors.primary,
            ),
            suffixIcon: cubit.isValidInput
                ? Icon(
                    Icons.check_circle,
                    color: AppColors.primary,
                    size: 18.sp,
                  )
                : null,
            filled: true,
            fillColor: AppColors.surfaceWhite,
            contentPadding: EdgeInsets.symmetric(
              vertical: 14.h,
              horizontal: 12.w,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        SizedBox(height: 16.h),
        Text(
          'Password',
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 8.h),
        TextFormField(
          controller: cubit.passwordController,
          obscureText: cubit.isPasswordObscured,
          validator: AppValidators.validatePassword,
          decoration: InputDecoration(
            prefixIcon: Icon(
              Icons.lock_outline,
              size: 20.sp,
              color: AppColors.primary,
            ),
            suffixIcon: IconButton(
              icon: Icon(
                cubit.isPasswordObscured
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: AppColors.textSecondary,
                size: 20.sp,
              ),
              onPressed: cubit.togglePasswordVisibility,
            ),
            filled: true,
            fillColor: AppColors.surfaceWhite,
            contentPadding: EdgeInsets.symmetric(vertical: 14.h),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            style: TextButton.styleFrom(padding: EdgeInsets.zero),
            onPressed: () =>
                Navigator.pushNamed(context, AppRoutes.forgotPassword),
            child: Text(
              'Forgot Password?',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
