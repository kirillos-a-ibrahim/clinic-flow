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
                    final doctorPhotoUrl = state is RecordsDirectoryLoaded
                        ? state.doctorPhotoUrl
                        : null;
                    return DoctorHeaderAppBar(
                      subtitle: '$doctorName • Patient Queue',
                      doctorName: doctorName,
                      avatarPath: doctorPhotoUrl,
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
                BlocBuilder<RecordsDirectoryCubit, RecordsDirectoryState>(
                  builder: (context, state) {
                    final cubit = context.read<RecordsDirectoryCubit>();
                    final selectedDate = state is RecordsDirectoryLoaded
                        ? state.selectedQueueDate
                        : cubit.selectedQueueDate;

                    return Row(
                      children: [
                        Expanded(
                          child: Text(
                            DateFormatter.fullDate(selectedDate),
                            style: AppTextStyles.headlineMedium,
                          ),
                        ),
                        SizedBox(width: 8.w),
                        _buildDateFilterPill(context, cubit, selectedDate),
                      ],
                    );
                  },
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

  Widget _buildDateFilterPill(
    BuildContext context,
    RecordsDirectoryCubit cubit,
    DateTime selectedDate,
  ) {
    return Material(
      color: AppColors.surfaceWhite,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20.r),
        side: BorderSide(
          color: AppColors.surfaceGrayBlue,
          width: 1.5.w,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildPillButton(
            icon: Icons.chevron_left,
            color: AppColors.textSecondary,
            onTap: () => cubit.selectQueueDate(
              selectedDate.subtract(const Duration(days: 1)),
            ),
          ),
          Container(
            width: 1.w,
            height: 16.h,
            color: AppColors.surfaceGrayBlue,
          ),
          _buildPillButton(
            icon: Icons.calendar_today_outlined,
            color: AppColors.primary,
            size: 15.sp,
            onTap: () => _pickQueueDate(context, cubit, selectedDate),
          ),
          Container(
            width: 1.w,
            height: 16.h,
            color: AppColors.surfaceGrayBlue,
          ),
          _buildPillButton(
            icon: Icons.chevron_right,
            color: AppColors.textSecondary,
            onTap: () => cubit.selectQueueDate(
              selectedDate.add(const Duration(days: 1)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPillButton({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
    double? size,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
        child: Icon(
          icon,
          size: size ?? 18.sp,
          color: color,
        ),
      ),
    );
  }

  Future<void> _pickQueueDate(
    BuildContext context,
    RecordsDirectoryCubit cubit,
    DateTime selectedDate,
  ) async {
    final now = DateTime.now();
    final firstDate = DateTime(now.year - 2);
    final lastDate = DateTime(now.year + 2);
    final safeInitial = selectedDate.isBefore(firstDate)
        ? firstDate
        : (selectedDate.isAfter(lastDate) ? lastDate : selectedDate);

    final picked = await showDatePicker(
      context: context,
      initialDate: safeInitial,
      firstDate: firstDate,
      lastDate: lastDate,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: AppColors.surfaceWhite,
              surface: AppColors.surfaceWhite,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && context.mounted) {
      cubit.selectQueueDate(picked);
    }
  }
}
