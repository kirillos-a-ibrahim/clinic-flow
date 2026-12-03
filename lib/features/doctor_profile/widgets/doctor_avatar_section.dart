import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/profile_avatar_image.dart';

class DoctorAvatarSection extends StatelessWidget {
  final String? fullName;
  final String? specialty;
  final String? suiteNumber;
  final String? photoUrl;
  final bool isVerified;

  const DoctorAvatarSection({
    super.key,
    this.fullName,
    this.specialty,
    this.suiteNumber,
    this.photoUrl,
    this.isVerified = true,
  });

  @override
  Widget build(BuildContext context) {
    final displayName = (fullName != null && fullName!.trim().isNotEmpty)
        ? fullName!.trim()
        : 'Dr. Jane Smith, MD';
    final displaySpecialty = (specialty != null && specialty!.trim().isNotEmpty)
        ? specialty!.trim()
        : 'General & Internal Medicine';
    final displaySuite = (suiteNumber != null && suiteNumber!.trim().isNotEmpty)
        ? 'ClinicFlow Central • ${suiteNumber!.trim()}'
        : 'ClinicFlow Central • Suite 4B';

    return Column(
      children: [
        Center(
          child: Container(
            padding: EdgeInsets.all(3.r),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.primaryMedium.withValues(alpha: 0.15),
                width: 2.w,
              ),
            ),
            child: ProfileAvatarImage(
              imageUrl: photoUrl,
              fullName: displayName,
              width: 110.r,
              height: 110.r,
              fontSize: 34.sp,
            ),
          ),
        ),
        SizedBox(height: 16.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              displayName,
              style: AppTextStyles.headlineMedium.copyWith(fontSize: 20.sp),
            ),
            if (isVerified) ...[
              SizedBox(width: 6.w),
              Icon(Icons.verified, color: AppColors.primaryMedium, size: 20.sp),
            ],
          ],
        ),
        SizedBox(height: 4.h),
        Text(
          displaySpecialty,
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 12.h),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
          decoration: BoxDecoration(
            color: AppColors.surfaceGrayBlue,
            borderRadius: BorderRadius.circular(20.r),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.apartment,
                size: 14.sp,
                color: AppColors.textSecondary,
              ),
              SizedBox(width: 6.w),
              Text(
                displaySuite,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
