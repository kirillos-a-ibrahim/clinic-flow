import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/date_formatter.dart';

class BookingBottomBar extends StatelessWidget {
  final DateTime? selectedDateTime;
  final VoidCallback? onConfirm;

  const BookingBottomBar({
    super.key,
    required this.selectedDateTime,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
      decoration: const BoxDecoration(
        color: AppColors.scaffoldBackground,
        border: Border(top: BorderSide(color: AppColors.surfaceGrayBlue)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: const BoxDecoration(
                    color: AppColors.primaryMedium,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    selectedDateTime == null
                        ? 'Select a time'
                        : DateFormatter.summary(selectedDateTime!),
                    style: AppTextStyles.titleLarge,
                  ),
                ),
                Text('In-Person Consultation',
                    style: AppTextStyles.bodyLarge),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: onConfirm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryMedium,
                  disabledBackgroundColor: AppColors.primaryLight,
                  foregroundColor: AppColors.surfaceWhite,
                  disabledForegroundColor: AppColors.surfaceWhite,
                  shape: const StadiumBorder(),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Confirm Appointment',
                      style: AppTextStyles.buttonText.copyWith(fontSize: 16.sp),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.arrow_forward, size: 22),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}