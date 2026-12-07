import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class DoctorBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final void Function(int) onTap;

  const DoctorBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const labels = ['Queue', 'Records', 'Profile'];
    const icons = [
      Icons.people_outline,
      Icons.folder_open_outlined,
      Icons.person_outline,
    ];

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite.withValues(alpha: 0.9),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(28.r),
          topRight: Radius.circular(28.r),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryMedium.withValues(alpha: 0.06),
            blurRadius: 20.r,
            offset: Offset(0, -4.h),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Container(
          height: 64.h,
          padding: EdgeInsets.symmetric(horizontal: 4.w),
          child: Row(
            children: List.generate(labels.length, (index) {
              final isSelected = currentIndex == index;
              final itemColor = isSelected
                  ? AppColors.primaryMedium
                  : AppColors.textSecondary;

              return Expanded(
                child: InkWell(
                  onTap: () => onTap(index),
                  borderRadius: BorderRadius.circular(16.r),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        icons[index],
                        size: 20.sp,
                        color: itemColor,
                      ),
                      SizedBox(height: 2.h),
                      Container(
                        width: 4.r,
                        height: 4.r,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.primaryMedium
                              : Colors.transparent,
                          shape: BoxShape.circle,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        labels[index],
                        style: AppTextStyles.caption.copyWith(
                          fontSize: 11.sp,
                          letterSpacing: 0.3,
                          color: itemColor,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
