import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../controller/cubit/consultation_state.dart';

class ConsultationTabs extends StatelessWidget {
  const ConsultationTabs({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final ConsultationTab selected;
  final ValueChanged<ConsultationTab> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.roleSwitcherBg,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          _TabItem(
            label: 'Digital Prescriptions',
            isSelected: selected == ConsultationTab.prescriptions,
            onTap: () => onChanged(ConsultationTab.prescriptions),
          ),
          _TabItem(
            label: 'Lab Tests (PDFs)',
            isSelected: selected == ConsultationTab.labTests,
            onTap: () => onChanged(ConsultationTab.labTests),
          ),
        ],
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  const _TabItem({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? AppColors.surfaceWhite : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: AppColors.textPrimary.withValues(alpha: 0.06),
                      blurRadius: 6.r,
                      offset: Offset(0, 2.h),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            style: AppTextStyles.bodySmall.copyWith(
              fontSize: 12.sp,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              color: isSelected
                  ? AppColors.primaryMedium
                  : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
