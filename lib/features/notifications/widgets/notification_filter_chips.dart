import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../controller/cubit/notifications_state.dart';

class NotificationFilterChips extends StatelessWidget {
  final NotificationFilter selected;
  final int Function(NotificationFilter) countFor;
  final ValueChanged<NotificationFilter> onSelected;

  const NotificationFilterChips({
    super.key,
    required this.selected,
    required this.countFor,
    required this.onSelected,
  });

  static const _labels = {
    NotificationFilter.all: 'All',
    NotificationFilter.urgent: 'Urgent',
    NotificationFilter.appointments: 'Appointments',
    NotificationFilter.records: 'Records',
  };

  @override
  Widget build(BuildContext context) {
    final filters = NotificationFilter.values;
    return SizedBox(
      height: 64,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        itemCount: filters.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, i) {
          final f = filters[i];
          final isSelected = f == selected;
          final count = countFor(f);
          return GestureDetector(
            onTap: () => onSelected(f),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 18),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primaryMedium
                    : AppColors.surfaceWhite,
                borderRadius: BorderRadius.circular(32),
              ),
              child: Row(
                children: [
                  Text(
                    _labels[f]!,
                    style: AppTextStyles.titleLarge.copyWith(
                      fontWeight: FontWeight.w500,
                      color: isSelected
                          ? AppColors.surfaceWhite
                          : AppColors.textSecondary,
                    ),
                  ),
                  if (f == NotificationFilter.urgent && count > 0) ...[
                    const SizedBox(width: 8),
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppColors.error,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.roleSwitcherBg,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      '$count',
                      style: AppTextStyles.bodyLarge.copyWith(
                        color: isSelected
                            ? AppColors.surfaceWhite
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}