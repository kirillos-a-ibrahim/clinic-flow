import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../cubit/doctor_profile_cubit.dart';
import '../widgets/doctor_avatar_section.dart';
import '../widgets/doctor_stats_card.dart';

class DoctorProfileScreen extends StatelessWidget {
  const DoctorProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => DoctorProfileCubit()..loadDoctorProfile(),
      child: BlocConsumer<DoctorProfileCubit, DoctorProfileState>(
        listener: (context, state) {
          if (state is DoctorProfileSignedOut) {
            Navigator.pushNamedAndRemoveUntil(
              context,
              AppRoutes.welcome,
              (route) => false,
            );
          } else if (state is DoctorProfileError) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.message)));
          }
        },
        builder: (context, state) {
          final cubit = context.read<DoctorProfileCubit>();
          final data = state is DoctorProfileLoaded
              ? state.doctorData
              : <String, dynamic>{};

          final fullName =
              (data['fullName'] ?? data['name'] ?? 'Dr. Jane Smith, MD')
                  .toString();
          final specialty = (data['specialty'] ?? 'General & Internal Medicine')
              .toString();
          final suiteNumber = (data['suiteNumber'] ?? '').toString();
          final photoUrl = (data['photoUrl'] ?? '').toString();
          final isVerified = data.containsKey('isVerified')
              ? data['isVerified'] == true
              : true;
          final expYears = data['experienceYears'] ?? data['experience'];
          final experienceText =
              expYears != null && expYears.toString().isNotEmpty
              ? '$expYears Yrs'
              : '12 Yrs';

          return Scaffold(
            backgroundColor: AppColors.scaffoldBackground,
            body: SafeArea(
              child: state is DoctorProfileLoading
                  ? const Center(child: CircularProgressIndicator())
                  : SingleChildScrollView(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 12.h,
                      ),
                      child: Column(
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
                                      child: Image.asset(
                                        AppAssets.logo,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 8.w),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            'ClinicFlow',
                                            style: AppTextStyles.titleMedium
                                                .copyWith(
                                                  fontWeight: FontWeight.bold,
                                                ),
                                          ),
                                          SizedBox(width: 4.w),
                                          Container(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 5.w,
                                              vertical: 1.h,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppColors.primaryLight
                                                  .withValues(alpha: 0.35),
                                              borderRadius:
                                                  BorderRadius.circular(6.r),
                                            ),
                                            child: Text(
                                              'MD',
                                              style: AppTextStyles.caption
                                                  .copyWith(
                                                    color:
                                                        AppColors.primaryMedium,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      Text(
                                        '$fullName • Doctor Profile',
                                        style: AppTextStyles.caption.copyWith(
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: () {},
                                  borderRadius: BorderRadius.circular(20.r),
                                  child: Container(
                                    padding: EdgeInsets.all(8.r),
                                    decoration: const BoxDecoration(
                                      color: AppColors.primaryMedium,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.person_outline,
                                      color: AppColors.surfaceWhite,
                                      size: 20.sp,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 28.h),
                          DoctorAvatarSection(
                            fullName: fullName,
                            specialty: specialty,
                            suiteNumber: suiteNumber,
                            photoUrl: photoUrl,
                            isVerified: isVerified,
                          ),
                          SizedBox(height: 20.h),
                          DoctorStatsCard(experienceText: experienceText),
                          SizedBox(height: 20.h),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                Navigator.pushNamed(
                                  context,
                                  AppRoutes.editDoctor,
                                ).then((_) {
                                  if (context.mounted) {
                                    cubit.loadDoctorProfile();
                                  }
                                });
                              },
                              icon: Icon(Icons.edit_outlined, size: 18.sp),
                              label: Text(
                                'Edit Profile',
                                style: AppTextStyles.buttonText.copyWith(
                                  fontSize: 15.sp,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primaryMedium,
                                foregroundColor: AppColors.surfaceWhite,
                                padding: EdgeInsets.symmetric(vertical: 16.h),
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16.r),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 10.h),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: cubit.signOut,
                              icon: Icon(
                                Icons.logout,
                                size: 18.sp,
                                color: AppColors.error,
                              ),
                              label: Text(
                                'Sign Out',
                                style: AppTextStyles.buttonText.copyWith(
                                  color: AppColors.error,
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.surfaceGrayBlue,
                                foregroundColor: AppColors.error,
                                elevation: 0,
                                padding: EdgeInsets.symmetric(vertical: 16.h),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16.r),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 16.h),
                        ],
                      ),
                    ),
            ),
          );
        },
      ),
    );
  }
}
