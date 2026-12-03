import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class UpcomingVisitCard extends StatelessWidget {
  final String? visitText;
  final String? statusText;
  final VoidCallback? onManageTap;

  const UpcomingVisitCard({
    super.key,
    this.visitText,
    this.statusText,
    this.onManageTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasVisit = visitText != null && visitText!.trim().isNotEmpty;
    final displayVisit = hasVisit ? visitText!.trim() : 'No upcoming visits';
    final displayStatus = hasVisit
        ? ((statusText != null && statusText!.trim().isNotEmpty)
              ? statusText!.trim()
              : 'Confirmed')
        : 'None';

    final badgeColor = hasVisit ? AppColors.success : AppColors.textSecondary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Next Upcoming Visit',
              style: AppTextStyles.titleLarge.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton(
              onPressed: onManageTap,
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                'Manage',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.primaryMedium,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        InkWell(
          onTap: onManageTap,
          borderRadius: BorderRadius.circular(16.r),
          child: Container(
            padding: EdgeInsets.all(16.r),
            decoration: BoxDecoration(
              color: AppColors.surfaceWhite,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(
                color: AppColors.textPrimary.withValues(alpha: 0.04),
                width: 1.w,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Icon(
                        Icons.calendar_month,
                        size: 22.sp,
                        color: AppColors.primaryMedium,
                      ),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: Text(
                          displayVisit,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodyMedium.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 8.w),
                Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                  decoration: BoxDecoration(
                    color: badgeColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Text(
                    displayStatus,
                    style: AppTextStyles.caption.copyWith(
                      color: hasVisit ? AppColors.primaryMedium : badgeColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
