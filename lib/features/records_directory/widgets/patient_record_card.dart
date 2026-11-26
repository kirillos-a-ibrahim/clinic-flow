import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class PatientRecordCard extends StatelessWidget {
  final String patientName;
  final String age;
  final String bloodGroup;
  final int prescriptionsCount;
  final int labsCount;
  final String? avatarAsset;
  final String? initials;
  final bool isActiveConsultation;
  final VoidCallback? onTap;

  const PatientRecordCard({
    super.key,
    required this.patientName,
    required this.age,
    required this.bloodGroup,
    required this.prescriptionsCount,
    required this.labsCount,
    this.avatarAsset,
    this.initials,
    this.isActiveConsultation = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
        margin: EdgeInsets.only(bottom: 12.h),
        padding: EdgeInsets.all(14.w),
        decoration: BoxDecoration(
          color: AppColors.surfaceWhite,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: isActiveConsultation
                ? AppColors.primaryMedium
                : AppColors.surfaceGrayBlue,
            width: isActiveConsultation ? 1.5.w : 1.w,
          ),
          boxShadow: isActiveConsultation
              ? [
                  BoxShadow(
                    color: AppColors.primaryMedium.withValues(alpha: 0.08),
                    blurRadius: 10.r,
                    offset: Offset(0, 3.h),
                  ),
                ]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isActiveConsultation)
              Padding(
                padding: EdgeInsets.only(bottom: 10.h),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                  decoration: BoxDecoration(
                    color: AppColors.roleSwitcherBg,
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6.w,
                        height: 6.h,
                        decoration: const BoxDecoration(
                          color: AppColors.primaryMedium,
                          shape: BoxShape.circle,
                        ),
                      ),
                      SizedBox(width: 5.w),
                      Text(
                        'Active Consultation',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.primaryMedium,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12.r),
                  child: avatarAsset != null
                      ? Image.asset(
                          avatarAsset!,
                          width: 48.w,
                          height: 48.h,
                          fit: BoxFit.cover,
                        )
                      : Container(
                          width: 48.w,
                          height: 48.h,
                          color: AppColors.roleSwitcherBg,
                          alignment: Alignment.center,
                          child: Text(
                            initials ?? (patientName.isNotEmpty ? patientName[0] : '?'),
                            style: AppTextStyles.titleMedium.copyWith(
                              color: AppColors.primaryMedium,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            patientName,
                            style: AppTextStyles.titleMedium.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(width: 6.w),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceGrayBlue,
                              borderRadius: BorderRadius.circular(4.r),
                            ),
                            child: Text(
                              bloodGroup,
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.primaryMedium,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        '$age yrs',
                        style: AppTextStyles.bodySmall,
                      ),
                      SizedBox(height: 6.h),
                      Row(
                        children: [
                          Icon(
                            Icons.medication_outlined,
                            size: 14.sp,
                            color: AppColors.textSecondary,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            '$prescriptionsCount Prescriptions',
                            style: AppTextStyles.bodySmall,
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 6.w),
                            child: Text(
                              '•',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.textMuted,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.description_outlined,
                            size: 14.sp,
                            color: AppColors.textSecondary,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            '$labsCount Labs',
                            style: AppTextStyles.bodySmall,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 20.sp,
                  color: isActiveConsultation
                      ? AppColors.primaryMedium
                      : AppColors.textMuted,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
