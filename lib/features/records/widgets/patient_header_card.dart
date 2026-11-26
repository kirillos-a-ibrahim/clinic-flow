import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../data/models/patient.dart';
import 'blood_type_chip.dart';
import 'patient_avatar.dart';

class PatientHeaderCard extends StatelessWidget {
  const PatientHeaderCard({super.key, required this.patient});

  final Patient patient;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.04),
            blurRadius: 8.r,
            offset: Offset(0, 2.h),
          ),
        ],
      ),
      child: Row(
        children: [
          PatientAvatar(patient: patient, size: 64.r),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        patient.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.headlineSmall.copyWith(
                          fontSize: 17.sp,
                        ),
                      ),
                    ),
                    BloodTypeChip(bloodType: patient.bloodType),
                  ],
                ),
                SizedBox(height: 2.h),
                Text(
                  '${patient.age} yrs • ${patient.gender} • ID #${patient.code}',
                  style: AppTextStyles.caption.copyWith(
                    fontSize: 11.sp,
                    color: AppColors.textSecondary,
                  ),
                ),
                if (patient.isCoverageVerified) ...[
                  SizedBox(height: 6.h),
                  Row(
                    children: [
                      Icon(
                        Icons.verified_user_outlined,
                        size: 14.sp,
                        color: AppColors.primaryMedium,
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        'Verified Active Coverage',
                        style: AppTextStyles.caption.copyWith(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w500,
                          color: AppColors.primaryMedium,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
