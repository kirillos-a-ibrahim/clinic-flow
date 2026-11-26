import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class BloodTypeChip extends StatelessWidget {
  const BloodTypeChip({super.key, required this.bloodType});

  final String bloodType;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: AppColors.roleSwitcherBg,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Text(
        bloodType,
        style: AppTextStyles.caption.copyWith(
          fontSize: 11.sp,
          fontWeight: FontWeight.w600,
          color: AppColors.primaryMedium,
        ),
      ),
    );
  }
}
