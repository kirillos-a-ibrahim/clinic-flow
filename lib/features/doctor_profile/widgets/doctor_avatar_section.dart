import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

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
    final hasPhoto = photoUrl != null && photoUrl!.trim().isNotEmpty;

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
            child: ClipRRect(
              borderRadius: BorderRadius.circular(60.r),
              child: hasPhoto
                  ? Image.network(
                      photoUrl!.trim(),
                      width: 110.r,
                      height: 110.r,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Image.asset(
                        AppAssets.doctorJaneAvatar,
                        width: 110.r,
                        height: 110.r,
                        fit: BoxFit.cover,
                      ),
                    )
                  : Image.asset(
                      AppAssets.doctorJaneAvatar,
                      width: 110.r,
                      height: 110.r,
                      fit: BoxFit.cover,
                    ),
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
