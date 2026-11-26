import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_colors.dart';

class QueuePatientTile extends StatelessWidget {
  final String patientName;
  final String appointmentTime;
  final bool isNextInLine;
  final VoidCallback? onTap;

  const QueuePatientTile({
    super.key,
    required this.patientName,
    required this.appointmentTime,
    this.isNextInLine = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
        margin: EdgeInsets.only(bottom: 12.h),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: AppColors.surfaceWhite,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: isNextInLine
                ? AppColors.primaryMedium
                : AppColors.surfaceGrayBlue,
            width: isNextInLine ? 1.5.w : 1.w,
          ),
          boxShadow: isNextInLine
              ? [
                  BoxShadow(
                    color: AppColors.primaryMedium.withValues(alpha: 0.06),
                    blurRadius: 10.r,
                    offset: Offset(0, 2.h),
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            Text(
              appointmentTime,
              style: TextStyle(
                fontSize: 15.sp,
                fontWeight: isNextInLine ? FontWeight.bold : FontWeight.w500,
                color: isNextInLine
                    ? AppColors.primaryMedium
                    : AppColors.textPrimary,
              ),
            ),
            SizedBox(width: 20.w),

            Expanded(
              child: Text(
                patientName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: isNextInLine ? FontWeight.bold : FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),

            Icon(
              Icons.chevron_right_rounded,
              size: 22.sp,
              color: isNextInLine
                  ? AppColors.primaryMedium
                  : AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}
