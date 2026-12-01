import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class PatientAvatarCard extends StatelessWidget {
  final String? fullName;
  final int? age;
  final String? bloodGroup;
  final String? photoUrl;
  final bool isVerified;

  const PatientAvatarCard({
    super.key,
    this.fullName,
    this.age,
    this.bloodGroup,
    this.photoUrl,
    this.isVerified = false,
  });

  @override
  Widget build(BuildContext context) {
    final displayName = (fullName != null && fullName!.trim().isNotEmpty)
        ? fullName!.trim()
        : 'Patient';
    final displayAge = age != null ? 'Age: $age yrs' : 'Age: --';
    final displayBlood = (bloodGroup != null && bloodGroup!.trim().isNotEmpty)
        ? 'Blood Type: ${bloodGroup!.trim()}'
        : 'Blood Type: --';
    final hasNetworkPhoto = photoUrl != null && photoUrl!.trim().isNotEmpty;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.r),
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
        children: [
          Container(
            padding: EdgeInsets.all(4.r),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.primaryMedium.withValues(alpha: 0.2),
                width: 2.w,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(50.r),
              child: hasNetworkPhoto
                  ? Image.network(
                      photoUrl!.trim(),
                      width: 80.r,
                      height: 80.r,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Image.asset(
                        AppAssets.patientAnnaSmith,
                        width: 80.r,
                        height: 80.r,
                        fit: BoxFit.cover,
                      ),
                    )
                  : Image.asset(
                      AppAssets.patientAnnaSmith,
                      width: 80.r,
                      height: 80.r,
                      fit: BoxFit.cover,
                    ),
            ),
          ),
          SizedBox(height: 12.h),
          Text(
            displayName,
            style: AppTextStyles.headlineSmall.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 10.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: AppColors.surfaceGrayBlue,
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  displayAge,
                  style: AppTextStyles.bodySmall.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: AppColors.surfaceGrayBlue,
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  displayBlood,
                  style: AppTextStyles.bodySmall.copyWith(
                    fontWeight: FontWeight.w500,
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
