import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/profile_avatar_image.dart';

class DoctorHeaderAppBar extends StatelessWidget {
  final String subtitle;
  final String? doctorName;
  final String? avatarPath;
  final String logoPath;
  final VoidCallback? onAvatarTap;

  const DoctorHeaderAppBar({
    super.key,
    required this.subtitle,
    this.doctorName,
    this.avatarPath,
    required this.logoPath,
    this.onAvatarTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Image.asset(
              logoPath,
              width: 34.w,
              height: 34.h,
              fit: BoxFit.contain,
            ),
            SizedBox(width: 8.w),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'ClinicFlow',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(width: 6.w),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 6.w,
                        vertical: 2.h,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.roleSwitcherBg,
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      child: Text(
                        'MD',
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryMedium,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 2.h),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
        GestureDetector(
          onTap: onAvatarTap,
          child: Container(
            width: 32.w,
            height: 32.h,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.primaryMedium.withValues(alpha: 0.3),
                width: 1.w,
              ),
            ),
            child: ProfileAvatarImage(
              imageUrl: avatarPath,
              fullName: doctorName ?? subtitle,
              width: 32.w,
              height: 32.h,
              borderRadius: BorderRadius.circular(20.r),
              fontSize: 12.sp,
            ),
          ),
        ),
      ],
    );
  }
}
