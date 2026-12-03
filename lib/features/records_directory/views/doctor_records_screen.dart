import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../cubit/records_directory_cubit.dart';
import '../cubit/records_directory_state.dart';
import '../widgets/doctor_header_app_bar.dart';
import '../widgets/patient_record_card.dart';
import '../widgets/records_search_bar.dart';

class DoctorRecordsScreen extends StatelessWidget {
  const DoctorRecordsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => RecordsDirectoryCubit()..getPatients(),
      child: Builder(
        builder: (context) {
          return Scaffold(
            backgroundColor: AppColors.scaffoldBackground,
            body: SafeArea(
              child: RefreshIndicator(
                color: AppColors.primaryMedium,
                onRefresh: () =>
                    context.read<RecordsDirectoryCubit>().getPatients(),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 14.h,
                  ),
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
                            subtitle: '$doctorName • Medical Records',
                            doctorName: doctorName,
                            avatarPath: doctorPhotoUrl,
                            logoPath: AppAssets.clinicFlowLogo,
                          );
                        },
                      ),
                      SizedBox(height: 20.h),
                      BlocBuilder<RecordsDirectoryCubit, RecordsDirectoryState>(
                        builder: (context, state) {
                          final count = state is RecordsDirectoryLoaded
                              ? state.patients.length
                              : 0;
                          return Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Patient Records',
                                style: AppTextStyles.headlineMedium,
                              ),
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 10.w,
                                  vertical: 4.h,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.roleSwitcherBg,
                                  borderRadius: BorderRadius.circular(20.r),
                                ),
                                child: Text(
                                  '$count Patients',
                                  style: AppTextStyles.caption.copyWith(
                                    color: AppColors.primaryMedium,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      SizedBox(height: 14.h),
                      RecordsSearchBar(
                        onChanged: (query) {
                          context.read<RecordsDirectoryCubit>().searchPatients(
                                query,
                              );
                        },
                      ),
                      SizedBox(height: 16.h),
                      BlocBuilder<RecordsDirectoryCubit, RecordsDirectoryState>(
                        builder: (context, state) {
                          if (state is RecordsDirectoryLoading) {
                            return Padding(
                              padding: EdgeInsets.symmetric(vertical: 40.h),
                              child: const Center(
                                child: CircularProgressIndicator(),
                              ),
                            );
                          }

                          if (state is RecordsDirectoryError) {
                            return Padding(
                              padding: EdgeInsets.symmetric(vertical: 40.h),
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
                            if (state.patients.isEmpty) {
                              return Padding(
                                padding: EdgeInsets.symmetric(vertical: 40.h),
                                child: Center(
                                  child: Column(
                                    children: [
                                      Icon(
                                        Icons.person_search_rounded,
                                        size: 48.sp,
                                        color: AppColors.textMuted,
                                      ),
                                      SizedBox(height: 8.h),
                                      Text(
                                        'No patients found',
                                        style: AppTextStyles.bodyMedium
                                            .copyWith(
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }

                            return ListView.builder(
                              itemCount: state.patients.length,
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemBuilder: (context, index) {
                                final patientData = state.patients[index];
                                return PatientRecordCard(
                                  patientName: patientData['name'],
                                  age: patientData['age'],
                                  bloodGroup: patientData['bloodGroup'],
                                  prescriptionsCount:
                                      patientData['prescriptions'],
                                  labsCount: patientData['labs'],
                                  avatarAsset: patientData['avatar'],
                                  initials: patientData['initials'],
                                  isActiveConsultation:
                                      patientData['isActive'],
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
        },
      ),
    );
  }
}
