import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../cubit/records_directory_cubit.dart';
import '../cubit/records_directory_state.dart';
import '../widgets/doctor_header_app_bar.dart';
import '../widgets/next_patient_hero_card.dart';
import '../widgets/queue_patient_tile.dart';

class DoctorQueueScreen extends StatelessWidget {
  const DoctorQueueScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => RecordsDirectoryCubit()..getQueue(),
      child: const _DoctorQueueBody(),
    );
  }
}

class _DoctorQueueBody extends StatelessWidget {
  const _DoctorQueueBody();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DoctorHeaderAppBar(
                subtitle: 'Dr. Jane Smith • Patient Queue',
                avatarPath: AppAssets.doctorJaneAvatar,
                logoPath: AppAssets.clinicFlowLogo,
              ),
              SizedBox(height: 20.h),
              Text(
                'ON DUTY • SUITE 4B',
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryMedium,
                  letterSpacing: 0.8,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                'Today, Friday Oct 11',
                style: TextStyle(
                  fontSize: 22.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: 20.h),

              // Hero Next Patient Card with BlocBuilder
              BlocBuilder<RecordsDirectoryCubit, RecordsDirectoryState>(
                builder: (context, state) {
                  if (state is RecordsDirectoryLoaded) {
                    final nextPatient = state.currentNextPatient;
                    if (nextPatient != null) {
                      return NextPatientHeroCard(
                        patientName: nextPatient['name'],
                        patientAge: nextPatient['age'],
                        appointmentReason: nextPatient['reason'],
                        appointmentTime: nextPatient['time'],
                        avatarPath: nextPatient['avatar'],
                        onCallNextTap: () {
                          final cubit = context.read<RecordsDirectoryCubit>();
                          final patient = cubit.patientForName(
                            nextPatient['name'] as String,
                            isActiveConsultation: true,
                          );
                          cubit.callNextPatient();
                          Navigator.pushNamed(
                            context,
                            AppRoutes.activeConsultation,
                            arguments: patient,
                          );
                        },
                        onRecordTap: () => Navigator.pushNamed(
                          context,
                          AppRoutes.activeConsultation,
                          arguments: context
                              .read<RecordsDirectoryCubit>()
                              .patientForName(nextPatient['name'] as String),
                        ),
                      );
                    } else {
                      return Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(20.w),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceWhite,
                          borderRadius: BorderRadius.circular(16.r),
                          border: Border.all(color: AppColors.surfaceGrayBlue),
                        ),
                        child: Center(
                          child: Column(
                            children: [
                              Icon(
                                Icons.check_circle_outline_rounded,
                                color: AppColors.primaryMedium,
                                size: 36.sp,
                              ),
                              SizedBox(height: 8.h),
                              Text(
                                'All patients have been called',
                                style: TextStyle(
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }
                  }
                  return const SizedBox.shrink();
                },
              ),
              SizedBox(height: 24.h),

              // Queue Section Header with dynamic count
              BlocBuilder<RecordsDirectoryCubit, RecordsDirectoryState>(
                builder: (context, state) {
                  final totalCount = state is RecordsDirectoryLoaded
                      ? state.queuePatients.length
                      : 0;

                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Patient Queue',
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.w,
                          vertical: 3.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceGrayBlue,
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        child: Text(
                          '$totalCount Total',
                          style: TextStyle(
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
              SizedBox(height: 12.h),

              // Queue List with BlocBuilder
              BlocBuilder<RecordsDirectoryCubit, RecordsDirectoryState>(
                builder: (context, state) {
                  if (state is RecordsDirectoryLoading) {
                    return Padding(
                      padding: EdgeInsets.symmetric(vertical: 30.h),
                      child: const Center(child: CircularProgressIndicator()),
                    );
                  }

                  if (state is RecordsDirectoryLoaded) {
                    final queueList = state.queuePatients;

                    if (queueList.isEmpty) {
                      return Padding(
                        padding: EdgeInsets.symmetric(vertical: 20.h),
                        child: Center(
                          child: Text(
                            'Queue is empty',
                            style: TextStyle(
                              fontSize: 14.sp,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      );
                    }

                    return ListView.builder(
                      itemCount: queueList.length,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemBuilder: (context, index) {
                        final patient = queueList[index];
                        return QueuePatientTile(
                          onTap: () => Navigator.pushNamed(
                            context,
                            AppRoutes.activeConsultation,
                            arguments: context
                                .read<RecordsDirectoryCubit>()
                                .patientForName(patient['name'] as String),
                          ),
                          patientName: patient['name'],
                          appointmentTime: patient['time'],
                          isNextInLine: patient['isNext'] ?? false,
                        );
                      },
                    );
                  }

                  return const SizedBox.shrink();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
