import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../cubit/welcome_cubit.dart';
import '../widgets/google_section.dart';
import '../widgets/login_fields.dart';
import '../widgets/role_switcher.dart';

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
                      SizedBox(height: 20.h),
                      RoleSwitcher(cubit: cubit),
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
                          onPressed: cubit.login,
                          child: Row(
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
