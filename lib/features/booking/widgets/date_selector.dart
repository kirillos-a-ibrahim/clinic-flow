import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/date_formatter.dart';

class DateSelector extends StatelessWidget {
  final List<DateTime> days;
  final DateTime selectedDate;
  final bool canGoPrevious;
  final ValueChanged<DateTime> onDateSelected;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  const DateSelector({
    super.key,
    required this.days,
    required this.selectedDate,
    required this.canGoPrevious,
    required this.onDateSelected,
    required this.onPrevious,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.calendar_month_outlined,
                color: AppColors.primaryMedium),
            const SizedBox(width: 8),
            Text(
              DateFormatter.monthYear(selectedDate),
              style: AppTextStyles.headlineMedium,
            ),
            const Spacer(),
            _ArrowButton(
              icon: Icons.chevron_left,
              onTap: canGoPrevious ? onPrevious : null,
            ),
            const SizedBox(width: 8),
            _ArrowButton(icon: Icons.chevron_right, onTap: onNext),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 90,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: days.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, i) {
              final day = days[i];
              final isSelected = DateFormatter.isSameDay(day, selectedDate);
              return GestureDetector(
                onTap: () => onDateSelected(day),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 62,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primaryMedium
                        : AppColors.surfaceWhite,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        DateFormatter.weekdayShort(day),
                        style: AppTextStyles.bodyLarge.copyWith(
                          color: isSelected
                              ? AppColors.surfaceWhite
                              : AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        DateFormatter.day2(day),
                        style: AppTextStyles.headlineMedium.copyWith(
                          color: isSelected
                              ? AppColors.surfaceWhite
                              : AppColors.textPrimary,
                        ),
                      ),
                      if (isSelected) ...[
                        const SizedBox(height: 4),
                        Container(
                          width: 5,
                          height: 5,
                          decoration: const BoxDecoration(
                            color: AppColors.surfaceWhite,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ArrowButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _ArrowButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: const BoxDecoration(
          color: AppColors.roleSwitcherBg,
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          color: onTap == null ? AppColors.textMuted : AppColors.textPrimary,
        ),
      ),
    );
  }
}