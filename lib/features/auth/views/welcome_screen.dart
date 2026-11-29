import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../cubit/welcome_cubit.dart';
import '../widgets/google_section.dart';
import '../widgets/login_fields.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => WelcomeCubit(),
      child: BlocConsumer<WelcomeCubit, WelcomeState>(
        listener: (context, state) {
          if (state is WelcomeLoginSuccessState) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Signed In Successfully!')),
            );
            Navigator.pushNamedAndRemoveUntil(
              context,
              state.isDoctor ? AppRoutes.doctorMainLayout : AppRoutes.patientHome,
              (route) => false,
            );
          } else if (state is WelcomeErrorState) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        builder: (context, state) {
          final cubit = context.read<WelcomeCubit>();

          return Scaffold(
            backgroundColor: AppColors.scaffoldBackground,
            body: SafeArea(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: 16.w,
                  vertical: 16.h,
                ),
                child: Form(
                  key: cubit.formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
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
                      SizedBox(height: 24.h),
                      Text(
                        'Welcome Back 👋',
                        style: AppTextStyles.headlineMedium,
                      ),
                      SizedBox(height: 24.h),
                      LoginFields(cubit: cubit),
                      SizedBox(height: 4.h),
                      SizedBox(
                        width: double.infinity,
                        height: 50.h,
                        child: ElevatedButton(
                          onPressed:
                              state is WelcomeLoadingState ? null : cubit.login,
                          child: state is WelcomeLoadingState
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
                                      'Sign In',
                                      style: AppTextStyles.buttonText.copyWith(
                                        fontSize: 16.sp,
                                      ),
                                    ),
                                    SizedBox(width: 8.w),
                                    Icon(
                                      Icons.arrow_forward,
                                      size: 18.sp,
                                      color: AppColors.surfaceWhite,
                                    ),
                                  ],
                                ),
                        ),
                      ),
                      SizedBox(height: 25.h),
                      const GoogleSection(),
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