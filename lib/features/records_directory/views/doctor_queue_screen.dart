import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/date_formatter.dart';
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
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BlocBuilder<RecordsDirectoryCubit, RecordsDirectoryState>(
                  builder: (context, state) {
                    final doctorName = state is RecordsDirectoryLoaded
                        ? state.doctorName
                        : 'Doctor';
                    return DoctorHeaderAppBar(
                      subtitle: '$doctorName • Patient Queue',
                      avatarPath: AppAssets.doctorJaneAvatar,
                      logoPath: AppAssets.clinicFlowLogo,
                    );
                  },
                ),
                SizedBox(height: 20.h),
                Text(
                  'ON DUTY • SUITE 4B',
                  style: AppTextStyles.caption.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryMedium,
                    letterSpacing: 0.8,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  DateFormatter.fullDate(DateTime.now()),
                  style: AppTextStyles.headlineMedium,
                ),
                SizedBox(height: 20.h),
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
                          onRecordTap: () {
                            final patient = context
                                .read<RecordsDirectoryCubit>()
                                .toPatientModel(nextPatient);
                            Navigator.pushNamed(
                              context,
                              AppRoutes.activeConsultation,
                              arguments: patient,
                            );
                          },
                          onCallNextTap: () {
                            context
                                .read<RecordsDirectoryCubit>()
                                .callNextPatient();
                          },
                        );
                      }

                      return Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(20.w),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceWhite,
                          borderRadius: BorderRadius.circular(16.r),
                          border: Border.all(
                            color: AppColors.surfaceGrayBlue,
                          ),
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
                                style: AppTextStyles.titleLarge,
                              ),
                            ],
                          ),
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
                SizedBox(height: 24.h),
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
                          style: AppTextStyles.headlineSmall.copyWith(
                            fontWeight: FontWeight.bold,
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
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
                SizedBox(height: 12.h),
                BlocBuilder<RecordsDirectoryCubit, RecordsDirectoryState>(
                  builder: (context, state) {
                    if (state is RecordsDirectoryLoading) {
                      return Padding(
                        padding: EdgeInsets.symmetric(vertical: 30.h),
                        child: const Center(child: CircularProgressIndicator()),
                      );
                    }

                    if (state is RecordsDirectoryError) {
                      return Padding(
                        padding: EdgeInsets.symmetric(vertical: 30.h),
                        child: Center(
                          child: Text(
                            state.message,
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: AppColors.error,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      );
                    }

                    if (state is RecordsDirectoryLoaded) {
                      final queueList = state.queuePatients;

                      if (queueList.isEmpty) {
                        return Padding(
                          padding: EdgeInsets.symmetric(vertical: 20.h),
                          child: Center(
                            child: Text(
                              state.currentNextPatient != null
                                  ? 'No more patients in queue'
                                  : 'Queue is empty',
                              style: AppTextStyles.bodyLarge,
                            ),
                          ),
                        );
                      }

                      return ListView.builder(
                        itemCount: queueList.length,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemBuilder: (context, index) {
                          final patientData = queueList[index];
                          return QueuePatientTile(
                            patientName: patientData['name'],
                            appointmentTime: patientData['time'],
                            isNextInLine: patientData['isNext'] ?? false,
                            onTap: () {
                              final patient = context
                                  .read<RecordsDirectoryCubit>()
                                  .toPatientModel(patientData);
                              Navigator.pushNamed(
                                context,
                                AppRoutes.activeConsultation,
                                arguments: patient,
                              );
                            },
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
      ),
    );
  }
}
