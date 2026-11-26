import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../data/models/patient.dart';

class PatientAvatar extends StatelessWidget {
  const PatientAvatar({
    super.key,
    required this.patient,
    this.size = 56,
    this.showActiveDot = false,
  });

  final Patient patient;
  final double size;
  final bool showActiveDot;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(size * 0.28);

    final initials = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.roleSwitcherBg,
        borderRadius: radius,
      ),
      child: Text(
        patient.initials,
        style: AppTextStyles.titleLarge.copyWith(
          fontSize: (size * 0.3).sp,
          fontWeight: FontWeight.w600,
          color: AppColors.primaryMedium,
        ),
      ),
    );

    final path = patient.avatarUrl ?? AppAssets.patientAnnaSmith;
    final content = ClipRRect(
      borderRadius: radius,
      child: path.startsWith('http')
          ? Image.network(
              path,
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => initials,
            )
          : Image.asset(
              path,
              width: size,
              height: size,
              fit: BoxFit.cover,
            ),
    );

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(child: content),
          if (showActiveDot)
            Positioned(
              left: -2.w,
              bottom: -2.h,
              child: Container(
                width: 14.r,
                height: 14.r,
                decoration: BoxDecoration(
                  color: AppColors.success,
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
    );
  }
}
