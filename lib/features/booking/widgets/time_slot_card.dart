import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/date_formatter.dart';
import '../controller/cubit/booking_state.dart';

class TimeSlotCard extends StatelessWidget {
  final TimeSlotModel slot;
  final bool isSelected;
  final VoidCallback onTap;

  const TimeSlotCard({
    super.key,
    required this.slot,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final booked = slot.isBooked;

    final Color bg = isSelected
        ? AppColors.primaryMedium
        : booked
        ? AppColors.surfaceGrayBlue
        : AppColors.surfaceWhite;

    final Color timeColor = isSelected
        ? AppColors.surfaceWhite
        : booked
        ? AppColors.textMuted
        : AppColors.textPrimary;

    final Color statusColor = isSelected
        ? AppColors.surfaceWhite
        : booked
        ? AppColors.textMuted
        : AppColors.primaryLight;

    return GestureDetector(
      onTap: booked ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: isSelected
                    ? CrossAxisAlignment.center
                    : CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    DateFormatter.time(slot.time),
                    style: AppTextStyles.headlineSmall.copyWith(
                      color: timeColor,
                      decoration: booked ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isSelected
                        ? 'Selected'
                        : booked
                        ? 'Booked'
                        : 'Available',
                    style: AppTextStyles.bodyLarge
                        .copyWith(fontSize: 15.sp, color: statusColor),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle,
                  color: AppColors.surfaceWhite, size: 24)
            else if (booked)
              const Icon(Icons.lock_outline,
                  color: AppColors.textMuted, size: 22)
            else
              Container(
                margin: const EdgeInsets.only(top: 4),
                width: 12,
                height: 12,
                decoration: const BoxDecoration(
                  color: AppColors.primaryLight,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }
}