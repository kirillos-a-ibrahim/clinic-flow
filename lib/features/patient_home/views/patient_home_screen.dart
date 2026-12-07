import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../cubit/patient_home_cubit.dart';
import '../widgets/doctor_card.dart';
import '../widgets/patient_header.dart';
import '../widgets/patient_nav_bar.dart';
import '../widgets/upcoming_visit_card.dart';

class PatientHomeScreen extends StatelessWidget {
  const PatientHomeScreen({super.key});

  Future<void> _openAndRefresh(
    BuildContext context,
    PatientHomeCubit cubit,
    String routeName,
  ) async {
    await Navigator.pushNamed(context, routeName);
    if (context.mounted) {
      cubit.loadHomeData();
    }
  }

  String _normalizeWhatsAppPhone(String rawPhone) {
    var digits = rawPhone.replaceAll(RegExp(r'[\s\-\+]'), '');
    digits = digits.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('00')) {
      digits = digits.substring(2);
    } else if (digits.startsWith('0')) {
      digits = '2$digits';
    }
    return digits;
  }

  Future<void> _openDoctorWhatsApp(
    BuildContext context, {
    required String phone,
    required String doctorName,
  }) async {
    final normalizedPhone = _normalizeWhatsAppPhone(phone);
    if (normalizedPhone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Doctor WhatsApp number is not available'),
        ),
      );
      return;
    }

    final trimmedName = doctorName.trim();
    final lowerName = trimmedName.toLowerCase();
    final displayDoctorName = trimmedName.isEmpty
        ? 'Doctor'
        : (lowerName.startsWith('dr.') || lowerName.startsWith('dr '))
            ? trimmedName
            : 'Dr. $trimmedName';
    final text = Uri.encodeComponent(
      'Hello $displayDoctorName, I have a question regarding my appointment on ClinicFlow.',
    );
    final uri = Uri.parse('https://wa.me/$normalizedPhone?text=$text');

    var launched = false;
    try {
      launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      launched = false;
    }

    if (!launched) {
      try {
        launched = await launchUrl(
          uri,
          mode: LaunchMode.platformDefault,
        );
      } catch (_) {
        launched = false;
      }
    }

    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not open WhatsApp right now.'),
        ),
      );
    }
  }

  void _handleNavTap(BuildContext context, PatientHomeCubit cubit, int index) {
    if (index == 0) {
      cubit.changeNavIndex(0);
      return;
    }
    if (index == 1) {
      Navigator.pushReplacementNamed(context, AppRoutes.confirmedAppointment);
    } else if (index == 2) {
      Navigator.pushReplacementNamed(context, AppRoutes.patientRecordsUploads);
    } else if (index == 3) {
      Navigator.pushReplacementNamed(context, AppRoutes.patientProfile);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => PatientHomeCubit()..loadHomeData(),
      child: BlocConsumer<PatientHomeCubit, PatientHomeState>(
        listener: (context, state) {
          if (state is PatientHomeError) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.message)));
          }
        },
        builder: (context, state) {
          final cubit = context.read<PatientHomeCubit>();

          final patientData = state is PatientHomeLoaded
              ? state.patientData
              : <String, dynamic>{};
          final doctorData = state is PatientHomeLoaded
              ? state.doctorData
              : <String, dynamic>{};
          final doctorPhone = state is PatientHomeLoaded
              ? state.doctorPhone
              : '';
          final doctorName =
              (doctorData['fullName'] ?? doctorData['name'] ?? '').toString();
          final visitText = state is PatientHomeLoaded
              ? state.upcomingVisitText
              : null;
          final visitStatus = state is PatientHomeLoaded
              ? state.upcomingVisitStatus
              : null;
          final hasUnread = state is PatientHomeLoaded
              ? state.hasUnreadNotifications
              : false;

          final expValue =
              doctorData['experienceYears'] ?? doctorData['experience'];
          final experienceText =
              expValue != null && expValue.toString().isNotEmpty
              ? '$expValue Years Clinical Practice'
              : null;

          return Scaffold(
            backgroundColor: AppColors.scaffoldBackground,
            body: SafeArea(
              child: state is PatientHomeLoading
                  ? const Center(child: CircularProgressIndicator())
                  : SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          PatientHeader(
                            fullName: (patientData['fullName'] ?? '')
                                .toString(),
                            photoUrl: (patientData['photoUrl'] ?? '')
                                .toString(),
                            hasUnreadNotifications: hasUnread,
                            onProfileTap: () => _openAndRefresh(
                              context,
                              cubit,
                              AppRoutes.patientProfile,
                            ),
                            onNotificationsTap: () => _openAndRefresh(
                              context,
                              cubit,
                              AppRoutes.patientNotifications,
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16.w),
                            child: Column(
                              children: [
                                DoctorCard(
                                  isAvailable: cubit.isAvailable,
                                  doctorName: doctorName,
                                  specialty: (doctorData['specialty'] ?? '')
                                      .toString(),
                                  experienceText: experienceText,
                                  workingHours:
                                      (doctorData['workingHours'] ?? '')
                                          .toString(),
                                  photoUrl: (doctorData['photoUrl'] ?? '')
                                      .toString(),
                                  onBookVisitTap: () => _openAndRefresh(
                                    context,
                                    cubit,
                                    AppRoutes.selectAppointment,
                                  ),
                                  onMessageTap: () => _openDoctorWhatsApp(
                                    context,
                                    phone: doctorPhone,
                                    doctorName: doctorName,
                                  ),
                                ),
                                SizedBox(height: 24.h),
                                UpcomingVisitCard(
                                  visitText: visitText,
                                  statusText: visitStatus,
                                  onManageTap: () => _openAndRefresh(
                                    context,
                                    cubit,
                                    AppRoutes.confirmedAppointment,
                                  ),
                                ),
                                SizedBox(height: 24.h),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
            bottomNavigationBar: PatientNavBar(
              currentIndex: cubit.currentIndex,
              onTap: (index) => _handleNavTap(context, cubit, index),
            ),
          );
        },
      ),
    );
  }
}
