import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class PatientHeader extends StatelessWidget {
  final String? fullName;
  final String? photoUrl;
  final VoidCallback? onProfileTap;
  final VoidCallback? onNotificationsTap;

  const PatientHeader({
    super.key,
    this.fullName,
    this.photoUrl,
    this.onProfileTap,
    this.onNotificationsTap,
  });

  String get _firstName {
    if (fullName == null || fullName!.trim().isEmpty) return 'there';
    return fullName!.trim().split(' ').first;
  }

  @override
  Widget build(BuildContext context) {
    final hasPhoto = photoUrl != null && photoUrl!.trim().isNotEmpty;

    return Stack(
      children: [
        Container(
          height: 210.h,
          width: double.infinity,
          color: AppColors.scaffoldBackground,
        ),
        Positioned(
          top: -40.h,
          left: -30.w,
          child: ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: 40.r, sigmaY: 40.r),
            child: Container(
              width: 200.r,
              height: 200.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primaryLight.withValues(alpha: 0.45),
              ),
            ),
          ),
        ),
        Positioned(
          top: -10.h,
          right: -20.w,
          child: ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: 40.r, sigmaY: 40.r),
            child: Container(
              width: 180.r,
              height: 180.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary.withValues(alpha: 0.20),
              ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      SizedBox(
                        width: 38.r,
                        height: 38.r,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10.r),
                          child: Image.asset(AppAssets.logo, fit: BoxFit.cover),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        'ClinicFlow\nHome',
                        style: AppTextStyles.bodyMedium.copyWith(
                          fontWeight: FontWeight.bold,
                          height: 1.1,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      IconButton(
                        onPressed: onNotificationsTap,
                        icon: Stack(
                          children: [
                            Icon(
                              Icons.notifications_none,
                              size: 26.sp,
                              color: AppColors.textPrimary,
                            ),
                            Positioned(
                              right: 2.w,
                              top: 2.h,
                              child: Container(
                                width: 8.r,
                                height: 8.r,
                                decoration: const BoxDecoration(
                                  color: AppColors.error,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 4.w),
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: onProfileTap,
                          borderRadius: BorderRadius.circular(20.r),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20.r),
                            child: hasPhoto
                                ? Image.network(
                                    photoUrl!.trim(),
                                    width: 32.r,
                                    height: 32.r,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Image.asset(
                                      AppAssets.patientAnnaSmith,
                                      width: 32.r,
                                      height: 32.r,
                                      fit: BoxFit.cover,
                                    ),
                                  )
                                : Image.asset(
                                    AppAssets.patientAnnaSmith,
                                    width: 32.r,
                                    height: 32.r,
                                    fit: BoxFit.cover,
                                  ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: 16.h),
              Text(
                'How can we help you today,\n$_firstName?',
                style: AppTextStyles.headlineMedium.copyWith(
                  fontSize: 23.sp,
                  fontWeight: FontWeight.w800,
                  height: 1.25,
                  letterSpacing: -0.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
