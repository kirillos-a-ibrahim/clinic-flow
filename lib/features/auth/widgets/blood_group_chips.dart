import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../cubit/register_cubit.dart';

class BloodGroupChips extends StatelessWidget {
  final RegisterCubit cubit;

  const BloodGroupChips({super.key, required this.cubit});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'BLOOD GROUP (OPTIONAL)',
            style: AppTextStyles.caption.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.textSecondary,
            ),
          ),
          SizedBox(height: 12.h),
          Wrap(
            spacing: 10.w,
            runSpacing: 10.h,
            children: RegisterCubit.bloodGroups.map((group) {
              final isSelected = cubit.selectedBloodGroup == group;
              return GestureDetector(
                onTap: () => cubit.selectBloodGroup(group),
                child: Container(
                  width: 72.w,
                  height: 42.h,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.roleSwitcherBg,
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Text(
                    group,
                    style: AppTextStyles.titleMedium.copyWith(
                      color: isSelected
                          ? AppColors.surfaceWhite
                          : AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
