import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class DoctorCard extends StatelessWidget {
  final bool isAvailable;
  final String? doctorName;
  final String? specialty;
  final String? experienceText;
  final String? workingHours;
  final String? photoUrl;
  final VoidCallback? onBookVisitTap;
  final VoidCallback? onMessageTap;

  const DoctorCard({
    super.key,
    required this.isAvailable,
    this.doctorName,
    this.specialty,
    this.experienceText,
    this.workingHours,
    this.photoUrl,
    this.onBookVisitTap,
    this.onMessageTap,
  });

  @override
  Widget build(BuildContext context) {
    final displayName = (doctorName != null && doctorName!.trim().isNotEmpty)
        ? doctorName!.trim()
        : 'Dr. Jane Smith, MD';
    final displaySpecialty = (specialty != null && specialty!.trim().isNotEmpty)
        ? specialty!.trim()
        : 'General & Internal Medicine';
    final displayExperience =
        (experienceText != null && experienceText!.trim().isNotEmpty)
        ? experienceText!.trim()
        : '12 Years Clinical Practice';
    final displayHours =
        (workingHours != null && workingHours!.trim().isNotEmpty)
        ? workingHours!.trim()
        : 'Mon – Fri: 8:00 AM – 6:00 PM • Sat: 9:00 AM – 1:00 PM';
    final hasPhoto = photoUrl != null && photoUrl!.trim().isNotEmpty;

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.03),
            blurRadius: 15.r,
            offset: Offset(0, 6.h),
          ),
        ],
        border: Border.all(
          color: AppColors.textPrimary.withValues(alpha: 0.04),
          width: 1.w,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16.r),
                    child: hasPhoto
                        ? Image.network(
                            photoUrl!.trim(),
                            width: 64.r,
                            height: 64.r,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Image.asset(
                              AppAssets.doctorJaneAvatar,
                              width: 64.r,
                              height: 64.r,
                              fit: BoxFit.cover,
                            ),
                          )
                        : Image.asset(
                            AppAssets.doctorJaneAvatar,
                            width: 64.r,
                            height: 64.r,
                            fit: BoxFit.cover,
                          ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 14.r,
                      height: 14.r,
                      decoration: BoxDecoration(
                        color: isAvailable
                            ? AppColors.success
                            : AppColors.error,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.surfaceWhite,
                          width: 2.w,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 3.h,
                      ),
                      decoration: BoxDecoration(
                        color: isAvailable
                            ? AppColors.success.withValues(alpha: 0.12)
                            : AppColors.error.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.circle,
                            size: 6.sp,
                            color: isAvailable
                                ? AppColors.success
                                : AppColors.error,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            isAvailable
                                ? 'Available for consultation'
                                : 'Unavailable',
                            style: AppTextStyles.caption.copyWith(
                              color: isAvailable
                                  ? AppColors.success
                                  : AppColors.error,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      displayName,
                      style: AppTextStyles.titleLarge.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(displaySpecialty, style: AppTextStyles.bodySmall),
                    Text(displayExperience, style: AppTextStyles.bodySmall),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 14.h),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
            decoration: BoxDecoration(
              color: AppColors.surfaceGrayBlue,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.access_time_rounded,
                  size: 18.sp,
                  color: AppColors.textPrimary,
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'CLINIC WORKING HOURS',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: 9.sp,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                      SizedBox(height: 1.h),
                      Text(
                        displayHours,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 14.h),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onBookVisitTap,
                  icon: Icon(Icons.calendar_today_outlined, size: 16.sp),
                  label: Text('Book Visit', style: AppTextStyles.buttonText),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryMedium,
                    foregroundColor: AppColors.surfaceWhite,
                    padding: EdgeInsets.symmetric(vertical: 16.h),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onMessageTap,
                  icon: Icon(
                    Icons.chat_bubble_outline,
                    size: 16.sp,
                    color: AppColors.primaryMedium,
                  ),
                  label: Text(
                    'Send Message',
                    style: AppTextStyles.buttonText.copyWith(
                      color: AppColors.primaryMedium,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.surfaceGrayBlue,
                    foregroundColor: AppColors.primaryMedium,
                    padding: EdgeInsets.symmetric(vertical: 16.h),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
