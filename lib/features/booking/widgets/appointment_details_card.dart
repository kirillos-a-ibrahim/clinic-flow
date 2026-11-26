import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/date_formatter.dart';
import 'booking_info_tile.dart';

class AppointmentDetailsCard extends StatelessWidget {
  final String doctorName;
  final String specialty;
  final String doctorImage;
  final DateTime appointmentTime;
  final String clinicAddress;
  final String locationDetails;

  const AppointmentDetailsCard({
    super.key,
    required this.doctorName,
    required this.specialty,
    required this.doctorImage,
    required this.appointmentTime,
    required this.clinicAddress,
    required this.locationDetails,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.surfaceGrayBlue),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: Image.asset(
                      doctorImage,
                      width: 72,
                      height: 72,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        width: 72,
                        height: 72,
                        color: AppColors.surfaceGrayBlue,
                        child: const Icon(Icons.person,
                            color: AppColors.primaryMedium),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 2,
                    right: 2,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: AppColors.surfaceWhite, width: 2),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(doctorName, style: AppTextStyles.headlineMedium),
                    const SizedBox(height: 2),
                    Text(specialty, style: AppTextStyles.bodyLarge),
                  ],
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Divider(height: 1, color: AppColors.surfaceGrayBlue),
          ),
          BookingInfoTile(
            icon: Icons.calendar_today_outlined,
            iconBg: AppColors.surfaceGrayBlue,
            iconColor: AppColors.primaryMedium,
            label: 'Date & Time',
            title: DateFormatter.fullDate(appointmentTime),
            subtitle:
            '${DateFormatter.timeNoPad(appointmentTime)} • In-Person Consultation',
            subtitleColor: AppColors.primaryMedium,
          ),
          const SizedBox(height: 14),
          BookingInfoTile(
            icon: Icons.location_on_outlined,
            iconBg: AppColors.roleSwitcherBg,
            iconColor: AppColors.primaryMedium,
            label: 'Clinic Location',
            title: clinicAddress,
            subtitle: '$locationDetails • Check-in desk on arrival',
          ),
        ],
      ),
    );
  }
}