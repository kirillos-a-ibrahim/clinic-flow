import '../../../core/routing/patient_navigation.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../patient_home/widgets/patient_nav_bar.dart';
import '../cubit/patient_profile_cubit.dart';
import '../widgets/patient_avatar_card.dart';
import '../widgets/patient_phone_card.dart';

class PatientProfileScreen extends StatelessWidget {
  const PatientProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => PatientProfileCubit(),
      child: BlocBuilder<PatientProfileCubit, PatientProfileState>(
        builder: (context, state) {
          final cubit = context.read<PatientProfileCubit>();

          return Scaffold(
            backgroundColor: AppColors.scaffoldBackground,
            body: SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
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
                                        borderRadius: BorderRadius.circular(
                                          10.r,
                                        ),
                                        child: Image.asset(
                                          AppAssets.logo,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 8.w),
                                    Text(
                                      'ClinicFlow\nProfile',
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
                                      onPressed: () {},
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
                                        onTap: () {},
                                        borderRadius: BorderRadius.circular(
                                          20.r,
                                        ),
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            20.r,
                                          ),
                                          child: Image.asset(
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
                            SizedBox(height: 24.h),
                            const PatientAvatarCard(),
                            SizedBox(height: 16.h),
                            const PatientPhoneCard(),
                          ],
                        ),
                      ),
                    ),
                    Column(
                      children: [
                        SizedBox(height: 12.h),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.pushNamed(
                                context,
                                AppRoutes.editPatient,
                              );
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
                        SizedBox(height: 8.h),
                        SizedBox(
                          width: double.infinity,
                          child: TextButton.icon(
                            onPressed: () {},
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
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.symmetric(vertical: 14.h),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16.r),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 8.h),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            bottomNavigationBar: PatientNavBar(
              currentIndex: cubit.currentIndex,
              onTap: (index) => PatientNavigation.selectTab(
                context,
                index,
                cubit.currentIndex,
              ),
            ),
          );
        },
      ),
    );
  }
}
