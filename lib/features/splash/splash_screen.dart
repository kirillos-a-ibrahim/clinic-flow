import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_gradients.dart';
import '../../../core/theme/app_text_styles.dart';
import 'cubit/splash_cubit.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SplashCubit(),
      child: BlocListener<SplashCubit, SplashState>(
        listener: (context, state) {
          if (state is SplashNavigateState) {
            Navigator.pushReplacementNamed(context, AppRoutes.welcome);
          }
        },
        child: Scaffold(
          body: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: AppGradients.splashGradient,
            ),
            child: Stack(
              children: [
                Positioned(
                  top: -80.h,
                  right: -60.w,
                  child: Container(
                    width: 300.r,
                    height: 300.r,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          AppColors.surfaceWhite.withValues(alpha: 0.15),
                          AppColors.surfaceWhite.withValues(alpha: 0.0),
                        ],
                        stops: const [0.2, 1.0],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: -40.h,
                  right: -40.w,
                  child: Container(
                    width: 260.r,
                    height: 260.r,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          AppColors.surfaceWhite.withValues(alpha: 0.15),
                          AppColors.surfaceWhite.withValues(alpha: 0.0),
                        ],
                        stops: const [0.2, 1.0],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: -100.h,
                  left: -80.w,
                  child: Container(
                    width: 384.r,
                    height: 384.r,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          AppColors.surfaceWhite.withValues(alpha: 0.08),
                          AppColors.surfaceWhite.withValues(alpha: 0.0),
                        ],
                        stops: const [0.2, 1.0],
                      ),
                    ),
                  ),
                ),
                SafeArea(
                  child: Column(
                    children: [
                      const Spacer(flex: 1),
                      Image.asset(
                        AppAssets.logo,
                        width: 90.w,
                        height: 90.h,
                        fit: BoxFit.contain,
                      ),
                      SizedBox(height: 16.h),
                      Text(
                        'ClinicFlow',
                        style: AppTextStyles.displayLarge.copyWith(
                          fontSize: 32.sp,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        'Modern Personal Healthcare',
                        style: AppTextStyles.bodyLarge.copyWith(
                          color: AppColors.surfaceWhite.withValues(alpha: 0.7),
                        ),
                      ),
                      SizedBox(height: 20.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 6.r,
                            height: 6.r,
                            decoration: const BoxDecoration(
                              color: AppColors.primaryLight,
                              shape: BoxShape.circle,
                            ),
                          ),
                          SizedBox(width: 6.w),
                          Container(
                            width: 40.w,
                            height: 6.r,
                            decoration: BoxDecoration(
                              color: AppColors.surfaceWhite.withValues(alpha: 0.3),
                              borderRadius: BorderRadius.circular(3.r),
                            ),
                          ),
                          SizedBox(width: 6.w),
                          Container(
                            width: 6.r,
                            height: 6.r,
                            decoration: const BoxDecoration(
                              color: AppColors.primaryMint,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Padding(
                        padding: EdgeInsets.only(bottom: 16.h),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.verified_user_outlined,
                              color: AppColors.surfaceWhite.withValues(alpha: 0.5),
                              size: 14.sp,
                            ),
                            SizedBox(width: 6.w),
                            Text(
                              'ClinicFlow v2.4 • Secure & HIPAA Compliant',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.surfaceWhite.withValues(alpha: 0.5),
                              ),
                            ),
                          ],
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
