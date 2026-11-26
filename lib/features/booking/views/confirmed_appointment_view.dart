import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../patient_home/widgets/patient_nav_bar.dart';
import '../widgets/appointment_details_card.dart';

class ConfirmedAppointmentView extends StatelessWidget {
  final String doctorName;
  final String specialty;
  final String location;
  final DateTime appointmentTime;
  final String clinicAddress;

  const ConfirmedAppointmentView({
    super.key,
    required this.doctorName,
    required this.specialty,
    required this.location,
    required this.appointmentTime,
    this.clinicAddress = 'ClinicFlow Central Tower, Level 4',
  });


  void _openNotifications(BuildContext context) {
    Navigator.pushNamed(context, AppRoutes.patientNotifications);
  }

  void _onNavTap(BuildContext context, int index) {
    switch (index) {
      case 0:
        Navigator.pushReplacementNamed(context, AppRoutes.patientHome);
        break;
      case 1:
        break;
      case 2:
        _comingSoon(context, 'Records');
        break;
      case 3:
        Navigator.pushReplacementNamed(context, AppRoutes.patientProfile);
        break;
    }
  }

  void _comingSoon(BuildContext context, String name) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$name screen is not connected yet')),
    );
  }


  void _reschedule(BuildContext context) {
    Navigator.pop(context);
  }

  void _cancelBooking(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surfaceWhite,
        title: Text('Cancel booking?', style: AppTextStyles.headlineSmall),
        content: Text(
          'Your appointment with $doctorName will be cancelled.',
          style: AppTextStyles.bodyLarge,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text('Keep it',
                style: AppTextStyles.titleMedium
                    .copyWith(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              Navigator.popUntil(context, (route) => route.isFirst);
            },
            child: Text('Yes, cancel',
                style: AppTextStyles.titleMedium
                    .copyWith(color: AppColors.error)),
          ),
        ],
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: _buildAppBar(context),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'ACTIVE BOOKING',
                              style: AppTextStyles.bodyMedium.copyWith(
                                letterSpacing: 1.2,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'My Appointment',
                              style: AppTextStyles.headlineMedium
                                  .copyWith(fontSize: 30.sp),
                            ),
                          ],
                        ),
                      ),
                      const _ConfirmedBadge(),
                    ],
                  ),
                  const SizedBox(height: 20),
                  AppointmentDetailsCard(
                    doctorName: doctorName,
                    specialty: specialty,
                    doctorImage: AppAssets.doctorJaneAvatar,
                    appointmentTime: appointmentTime,
                    clinicAddress: clinicAddress,
                    locationDetails: location,
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed: () => _reschedule(context),
                    icon: const Icon(Icons.edit_calendar_outlined),
                    label: Text(
                      'Reschedule Appointment',
                      style: AppTextStyles.buttonText.copyWith(
                        fontSize: 16.sp,
                        color: AppColors.primaryMedium,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.surfaceGrayBlue,
                      foregroundColor: AppColors.primaryMedium,
                      shape: const StadiumBorder(),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                TextButton(
                  onPressed: () => _cancelBooking(context),
                  child: Text('Cancel Booking',
                      style: AppTextStyles.titleLarge.copyWith(
                          fontWeight: FontWeight.w500)),
                ),
              ],
            ),
          ),
          PatientNavBar(
            currentIndex: 1,
            onTap: (i) => _onNavTap(context, i),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: false,
      centerTitle: false,
      toolbarHeight: 72,
      scrolledUnderElevation: 0,
      titleSpacing: 24,
      title: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              AppAssets.clinicFlowLogo,
              width: 44,
              height: 44,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('ClinicFlow', style: AppTextStyles.bodyLarge),
                Text(
                  'Confirmed Appointment',
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.headlineSmall,
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        GestureDetector(
          onTap: () => _openNotifications(context),
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.notifications_none,
                    size: 28, color: AppColors.textPrimary),
                Positioned(
                  top: 0,
                  right: 2,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(
                      color: AppColors.error,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        Padding(
          padding: const EdgeInsets.only(right: 24),
          child: ClipOval(
            child: Image.asset(
              AppAssets.patientAnnaSmith,
              width: 46,
              height: 46,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const CircleAvatar(
                radius: 23,
                backgroundColor: AppColors.surfaceGrayBlue,
                child: Icon(Icons.person, color: AppColors.primaryMedium),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ConfirmedBadge extends StatelessWidget {
  const _ConfirmedBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceGrayBlue,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: const BoxDecoration(
              color: AppColors.primaryLight,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'Confirmed',
            style: AppTextStyles.titleMedium
                .copyWith(color: AppColors.primaryMedium),
          ),
        ],
      ),
    );
  }
}