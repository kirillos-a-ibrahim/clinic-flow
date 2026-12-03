import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/profile_avatar_image.dart';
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

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: ProfileAvatarImage(
              imageUrl: patient.avatarUrl,
              fullName: patient.name,
              width: size,
              height: size,
              borderRadius: radius,
              fontSize: (size * 0.3).sp,
            ),
          ),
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
