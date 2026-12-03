import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/profile_avatar_image.dart';
import '../../patient_home/widgets/patient_nav_bar.dart';
import '../controller/cubit/confirmed_appointment_cubit.dart';
import '../controller/cubit/confirmed_appointment_state.dart';
import '../widgets/appointment_details_card.dart';
import 'select_appointment_view.dart';

class ConfirmedAppointmentView extends StatelessWidget {
  final String location;
  final String clinicAddress;

  // الراوتر لسه بيبعتهم، بس الشاشة بقت تقرأ الحجز الحقيقي من Firestore.
  final String? doctorName;
  final String? specialty;
  final DateTime? appointmentTime;

  const ConfirmedAppointmentView({
    super.key,
    this.doctorName,
    this.specialty,
    this.appointmentTime,
    this.location = 'West Wing, Suite 4B',
    this.clinicAddress = 'ClinicFlow Central Tower, Level 4',
  });

  Future<void> _openNotifications(
    BuildContext context,
    ConfirmedAppointmentCubit cubit,
  ) async {
    await Navigator.pushNamed(context, AppRoutes.patientNotifications);
    if (context.mounted) {
      cubit.load();
    }
  }

  void _onNavTap(BuildContext context, int index) {
    switch (index) {
      case 0:
        Navigator.pushReplacementNamed(context, AppRoutes.patientHome);
        break;
      case 1:
        break;
      case 2:
        Navigator.pushReplacementNamed(
            context, AppRoutes.patientRecordsUploads);
        break;
      case 3:
        Navigator.pushReplacementNamed(context, AppRoutes.patientProfile);
        break;
    }
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _reschedule(
      BuildContext context,
      ConfirmedAppointmentCubit cubit,
      AppointmentInfo appointment,
      ) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            SelectAppointmentView(rescheduleAppointmentId: appointment.id),
      ),
    );
    if (changed == true) cubit.load();
  }

  void _confirmCancel(
      BuildContext context,
      ConfirmedAppointmentCubit cubit,
      AppointmentInfo appointment,
      ) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surfaceWhite,
        title: Text('Cancel booking?', style: AppTextStyles.headlineSmall),
        content: Text(
          'Your appointment with ${appointment.doctorName} will be cancelled.',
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
            onPressed: () async {
              Navigator.pop(dialogContext);
              final error = await cubit.cancel();
              if (!context.mounted) return;
              if (error != null) {
                _showMessage(context, error);
                return;
              }
              Navigator.pushNamedAndRemoveUntil(
                context,
                AppRoutes.patientHome,
                    (route) => false,
              );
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
    return BlocProvider(
      create: (_) => ConfirmedAppointmentCubit()..load(),
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        appBar: _buildAppBar(context),
        body: Column(
          children: [
            Expanded(
              child: BlocBuilder<ConfirmedAppointmentCubit,
                  ConfirmedAppointmentState>(
                builder: (context, state) {
                  final cubit = context.read<ConfirmedAppointmentCubit>();
                  switch (state.status) {
                    case ConfirmedStatus.loading:
                      return const Center(child: CircularProgressIndicator());
                    case ConfirmedStatus.error:
                      return _MessageView(
                        icon: Icons.wifi_off,
                        text: state.message ?? 'Something went wrong.',
                        buttonLabel: 'Try again',
                        onPressed: cubit.load,
                      );
                    case ConfirmedStatus.empty:
                      return _MessageView(
                        icon: Icons.event_busy_outlined,
                        text: 'You have no upcoming appointment.',
                        buttonLabel: 'Book a visit',
                        onPressed: () => Navigator.pushReplacementNamed(
                            context, AppRoutes.selectAppointment),
                      );
                    case ConfirmedStatus.loaded:
                      return _buildLoaded(context, cubit, state);
                  }
                },
              ),
            ),
            PatientNavBar(
              currentIndex: 1,
              onTap: (i) => _onNavTap(context, i),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoaded(
      BuildContext context,
      ConfirmedAppointmentCubit cubit,
      ConfirmedAppointmentState state,
      ) {
    final appointment = state.appointment!;

    return Column(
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
                    _ConfirmedBadge(status: appointment.status),
                  ],
                ),
                const SizedBox(height: 20),
                AppointmentDetailsCard(
                  doctorName: appointment.doctorName,
                  specialty: appointment.specialty,
                  doctorImage: appointment.doctorPhoto,
                  appointmentTime: appointment.time,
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
                  onPressed: state.isBusy
                      ? null
                      : () => _reschedule(context, cubit, appointment),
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
                onPressed: state.isBusy
                    ? null
                    : () => _confirmCancel(context, cubit, appointment),
                child: state.isBusy
                    ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : Text(
                  'Cancel Booking',
                  style: AppTextStyles.titleLarge
                      .copyWith(fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
        ),
      ],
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
        BlocBuilder<ConfirmedAppointmentCubit, ConfirmedAppointmentState>(
          builder: (context, state) {
            final cubit = context.read<ConfirmedAppointmentCubit>();
            return GestureDetector(
              onTap: () => _openNotifications(context, cubit),
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const Icon(
                      Icons.notifications_none,
                      size: 28,
                      color: AppColors.textPrimary,
                    ),
                    if (state.hasUnreadNotifications)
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
            );
          },
        ),
        const SizedBox(width: 8),
        Padding(
          padding: const EdgeInsets.only(right: 24),
          child: GestureDetector(
            onTap: () =>
                Navigator.pushNamed(context, AppRoutes.patientProfile),
            child: BlocBuilder<ConfirmedAppointmentCubit,
                ConfirmedAppointmentState>(
              builder: (context, state) {
                return ProfileAvatarImage(
                  imageUrl: state.patientPhoto,
                  fullName: state.patientName,
                  width: 46,
                  height: 46,
                  fontSize: 15,
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _MessageView extends StatelessWidget {
  final IconData icon;
  final String text;
  final String buttonLabel;
  final VoidCallback onPressed;

  const _MessageView({
    required this.icon,
    required this.text,
    required this.buttonLabel,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: AppColors.textMuted),
            const SizedBox(height: 16),
            Text(
              text,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyLarge,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryMedium,
                foregroundColor: AppColors.surfaceWhite,
                shape: const StadiumBorder(),
                minimumSize: const Size(180, 48),
              ),
              child: Text(buttonLabel, style: AppTextStyles.buttonText),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConfirmedBadge extends StatelessWidget {
  final String status;

  const _ConfirmedBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final isInConsultation = status.toLowerCase() == 'in_consultation';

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
            decoration: BoxDecoration(
              color:
                  isInConsultation ? AppColors.success : AppColors.primaryLight,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            isInConsultation ? 'In Consultation' : 'Confirmed',
            style: AppTextStyles.titleMedium
                .copyWith(color: AppColors.primaryMedium),
          ),
        ],
      ),
    );
  }
}