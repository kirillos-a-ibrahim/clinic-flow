import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/validators.dart';
import '../cubit/register_cubit.dart';
import '../widgets/blood_group_chips.dart';
import '../widgets/register_field_card.dart';
import '../widgets/role_switcher.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => RegisterCubit(),
      child: BlocConsumer<RegisterCubit, RegisterState>(
        listener: (context, state) {
          if (state is RegisterSuccessState) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Account Created Successfully!')),
            );
            Navigator.pushNamedAndRemoveUntil(
              context,
              state.isPatient
                  ? AppRoutes.patientHome
                  : AppRoutes.doctorMainLayout,
              (route) => false,
            );
          } else if (state is RegisterErrorState) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        builder: (context, state) {
          final cubit = context.read<RegisterCubit>();

          return Scaffold(
            backgroundColor: AppColors.scaffoldBackground,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              automaticallyImplyLeading: false,
              title: SafeArea(
                child: Row(
                  children: [
                    IconButton(
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      icon: Icon(
                        Icons.arrow_back_ios_new,
                        color: AppColors.textPrimary,
                        size: 20.sp,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                    SizedBox(width: 8.w),
                    Image.asset(
                      AppAssets.logo,
                      width: 32.w,
                      height: 32.h,
                    ),
                    SizedBox(width: 2.w),
                    Text(
                      'ClinicFlow',
                      style: AppTextStyles.titleLarge.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                SafeArea(
                  child: Padding(
                    padding: EdgeInsets.only(right: 16.w),
                    child: CircleAvatar(
                      radius: 18.r,
                      backgroundColor: AppColors.primary,
                      child: cubit.isPatient
                          ? Icon(
                              Icons.person,
                              color: AppColors.surfaceWhite,
                              size: 20.sp,
                            )
                          : Image.asset(
                              AppAssets.doctorIcon,
                              width: 20.r,
                              height: 20.r,
                              color: AppColors.surfaceWhite,
                            ),
                    ),
                  ),
                ),
              ],
            ),
            body: SafeArea(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: 20.w,
                  vertical: 12.h,
                ),
                child: Form(
                  key: cubit.formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RoleSwitcher(
                        isPatient: cubit.isPatient,
                        onChanged: cubit.changeRole,
                      ),
                      SizedBox(height: 20.h),
                      Text(
                        'Create Account 👋',
                        style: AppTextStyles.headlineMedium,
                      ),
                      SizedBox(height: 20.h),
                      RegisterFieldCard(
                        label: cubit.isPatient
                            ? 'FULL NAME'
                            : 'FULL NAME & TITLE',
                        field: TextFormField(
                          controller: cubit.fullNameController,
                          validator: (value) => AppValidators.validateRequired(
                            value,
                            fieldName: cubit.isPatient
                                ? 'Full name'
                                : 'Full name & title',
                          ),
                          decoration: InputDecoration(
                            hintText: cubit.isPatient
                                ? 'Ahmed Mohamed'
                                : 'Dr. Ahmed Mohamed, MD',
                            hintStyle: AppTextStyles.bodyLarge.copyWith(
                              color: AppColors.textMuted,
                            ),
                            prefixIcon: Padding(
                              padding: EdgeInsets.all(6.r),
                              child: CircleAvatar(
                                radius: 18.r,
                                backgroundColor: AppColors.scaffoldBackground,
                                child: Icon(
                                  Icons.person_outline,
                                  color: AppColors.primary,
                                  size: 20.sp,
                                ),
                              ),
                            ),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      SizedBox(height: 16.h),
                      RegisterFieldCard(
                        label: 'EMAIL',
                        field: TextFormField(
                          controller: cubit.emailController,
                          keyboardType: TextInputType.emailAddress,
                          validator: AppValidators.validateEmail,
                          decoration: InputDecoration(
                            hintText: 'ahmed@gmail.com',
                            hintStyle: AppTextStyles.bodyLarge.copyWith(
                              color: AppColors.textMuted,
                            ),
                            prefixIcon: Padding(
                              padding: EdgeInsets.all(6.r),
                              child: CircleAvatar(
                                radius: 18.r,
                                backgroundColor: AppColors.scaffoldBackground,
                                child: Icon(
                                  Icons.email_outlined,
                                  color: AppColors.primary,
                                  size: 20.sp,
                                ),
                              ),
                            ),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      SizedBox(height: 16.h),
                      RegisterFieldCard(
                        label: 'PASSWORD',
                        field: TextFormField(
                          controller: cubit.passwordController,
                          obscureText: cubit.isPasswordObscured,
                          validator: AppValidators.validatePassword,
                          decoration: InputDecoration(
                            prefixIcon: Padding(
                              padding: EdgeInsets.all(6.r),
                              child: CircleAvatar(
                                radius: 18.r,
                                backgroundColor: AppColors.scaffoldBackground,
                                child: Icon(
                                  Icons.lock_outline,
                                  color: AppColors.primary,
                                  size: 20.sp,
                                ),
                              ),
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
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      SizedBox(height: 16.h),
                      if (cubit.isPatient) ...[
                        RegisterFieldCard(
                          label: 'DATE OF BIRTH',
                          field: TextFormField(
                            controller: cubit.dateOfBirthController,
                            readOnly: true,
                            onTap: () => cubit.pickDateOfBirth(context),
                            validator: (value) =>
                                AppValidators.validateRequired(
                              value,
                              fieldName: 'Date of birth',
                            ),
                            decoration: InputDecoration(
                              hintText: '32 years (May 14, 1992)',
                              hintStyle: AppTextStyles.bodyLarge.copyWith(
                                color: AppColors.textMuted,
                              ),
                              prefixIcon: Padding(
                                padding: EdgeInsets.all(6.r),
                                child: CircleAvatar(
                                  radius: 18.r,
                                  backgroundColor: AppColors.scaffoldBackground,
                                  child: Icon(
                                    Icons.cake_outlined,
                                    color: AppColors.primary,
                                    size: 20.sp,
                                  ),
                                ),
                              ),
                              suffixIcon: Icon(
                                Icons.calendar_today_outlined,
                                size: 18.sp,
                                color: AppColors.textSecondary,
                              ),
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                        SizedBox(height: 16.h),
                        RegisterFieldCard(
                          label: 'PHONE NUMBER',
                          trailing: state is RegisterPhoneVerificationState &&
                                  state.isPhoneVerified
                              ? Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 8.w,
                                    vertical: 2.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.success
                                        .withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(12.r),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.check,
                                        size: 12.sp,
                                        color: AppColors.success,
                                      ),
                                      SizedBox(width: 4.w),
                                      Text(
                                        'Verified',
                                        style: AppTextStyles.caption.copyWith(
                                          color: AppColors.success,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : null,
                          field: TextFormField(
                            controller: cubit.phoneNumberController,
                            keyboardType: TextInputType.phone,
                            onChanged: cubit.checkPhoneVerification,
                            validator: AppValidators.validatePhone,
                            decoration: InputDecoration(
                              hintText: '01xxxxxxxxx',
                              hintStyle: AppTextStyles.bodyLarge.copyWith(
                                color: AppColors.textMuted,
                              ),
                              prefixIcon: Padding(
                                padding: EdgeInsets.all(6.r),
                                child: CircleAvatar(
                                  radius: 18.r,
                                  backgroundColor: AppColors.scaffoldBackground,
                                  child: Icon(
                                    Icons.phone_outlined,
                                    color: AppColors.primary,
                                    size: 20.sp,
                                  ),
                                ),
                              ),
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                        SizedBox(height: 16.h),
                        BloodGroupChips(cubit: cubit),
                      ] else ...[
                        RegisterFieldCard(
                          label: 'MEDICAL SPECIALTY',
                          field: TextFormField(
                            controller: cubit.specialtyController,
                            validator: (value) =>
                                AppValidators.validateRequired(
                              value,
                              fieldName: 'Medical specialty',
                            ),
                            decoration: InputDecoration(
                              hintText: 'General & Internal Medicine',
                              hintStyle: AppTextStyles.bodyLarge.copyWith(
                                color: AppColors.textMuted,
                              ),
                              prefixIcon: Padding(
                                padding: EdgeInsets.all(6.r),
                                child: CircleAvatar(
                                  radius: 18.r,
                                  backgroundColor: AppColors.scaffoldBackground,
                                  child: Padding(
                                    padding: EdgeInsets.all(8.r),
                                    child: Image.asset(
                                      AppAssets.doctorIcon,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                              ),
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                        SizedBox(height: 16.h),
                        RegisterFieldCard(
                          label: 'CLINICAL EXPERIENCE',
                          trailing: Text(
                            'Years in Practice',
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          field: TextFormField(
                            controller: cubit.experienceController,
                            keyboardType: TextInputType.number,
                            validator: (value) =>
                                AppValidators.validateRequired(
                              value,
                              fieldName: 'Clinical experience',
                            ),
                            decoration: InputDecoration(
                              hintText: '12 Years',
                              hintStyle: AppTextStyles.bodyLarge.copyWith(
                                color: AppColors.textMuted,
                              ),
                              prefixIcon: Padding(
                                padding: EdgeInsets.all(6.r),
                                child: CircleAvatar(
                                  radius: 18.r,
                                  backgroundColor: AppColors.scaffoldBackground,
                                  child: Icon(
                                    Icons.workspace_premium_outlined,
                                    color: AppColors.primary,
                                    size: 20.sp,
                                  ),
                                ),
                              ),
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                      ],
                      SizedBox(height: 24.h),
                      SizedBox(
                        width: double.infinity,
                        height: 52.h,
                        child: ElevatedButton(
                          onPressed: state is RegisterLoadingState
                              ? null
                              : cubit.register,
                          child: state is RegisterLoadingState
                              ? SizedBox(
                                  width: 22.r,
                                  height: 22.r,
                                  child: const CircularProgressIndicator(
                                    color: AppColors.surfaceWhite,
                                    strokeWidth: 2.5,
                                  ),
                                )
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      'Create Account',
                                      style: AppTextStyles.buttonText.copyWith(
                                        fontSize: 16.sp,
                                      ),
                                    ),
                                    SizedBox(width: 8.w),
                                    Icon(
                                      Icons.arrow_forward,
                                      color: AppColors.surfaceWhite,
                                      size: 18.sp,
                                    ),
                                  ],
                                ),
                        ),
                      ),
                      SizedBox(height: 16.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Already have an account? ',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          GestureDetector(
                            onTap: () => Navigator.pushNamed(
                              context,
                              AppRoutes.welcome,
                            ),
                            child: Text(
                              'Sign In',
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 10.h),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}