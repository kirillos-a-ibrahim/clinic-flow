import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../cubit/welcome_cubit.dart';

class RoleSwitcher extends StatelessWidget {
  final WelcomeCubit cubit;

  const RoleSwitcher({super.key, required this.cubit});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(6.r),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.04),
            blurRadius: 10.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: Container(
        height: 48.h,
        decoration: BoxDecoration(
          color: AppColors.surfaceGrayBlue,
          borderRadius: BorderRadius.circular(20.r),
        ),
        padding: EdgeInsets.all(4.r),
        child: Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => cubit.changeRole(true),
                child: Container(
                  decoration: BoxDecoration(
                    color: cubit.isPatient
                        ? AppColors.primary
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.person_outline,
                        color: cubit.isPatient
                            ? AppColors.surfaceWhite
                            : AppColors.textSecondary,
                        size: 18.sp,
                      ),
                      SizedBox(width: 6.w),
                      Text(
                        'Patient',
                        style: AppTextStyles.titleMedium.copyWith(
                          color: cubit.isPatient
                              ? AppColors.surfaceWhite
                              : AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: GestureDetector(
                onTap: () => cubit.changeRole(false),
                child: Container(
                  decoration: BoxDecoration(
                    color: !cubit.isPatient
                        ? AppColors.primary
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        AppAssets.doctorIcon,
                        width: 18.r,
                        height: 18.r,
                        color: !cubit.isPatient
                            ? AppColors.surfaceWhite
                            : AppColors.textSecondary,
                      ),
                      SizedBox(width: 6.w),
                      Text(
                        'Doctor',
                        style: AppTextStyles.titleMedium.copyWith(
                          color: !cubit.isPatient
                              ? AppColors.surfaceWhite
                              : AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
