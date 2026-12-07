import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/date_formatter.dart';
import '../controller/cubit/notifications_state.dart';

class NotificationCard extends StatelessWidget {
  final NotificationModel notification;
  final VoidCallback onTap;
  final VoidCallback onLocationTap;
  final VoidCallback onMapTap;
  final VoidCallback onClaim;
  final VoidCallback onPass;

  const NotificationCard({
    super.key,
    required this.notification,
    required this.onTap,
    required this.onLocationTap,
    required this.onMapTap,
    required this.onClaim,
    required this.onPass,
  });

  @override
  Widget build(BuildContext context) {
    final n = notification;
    final style = _TypeStyle.of(n.type);
    final isUrgent = n.type == NotificationType.liveQueue;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceWhite,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: AppColors.surfaceGrayBlue),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isUrgent)
                Container(
                  height: 4,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.error,
                        AppColors.primaryLight,
                        AppColors.primaryMedium,
                      ],
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _IconBox(style: style, showDot: !n.isRead, isUrgent: isUrgent),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(child: _TagPill(text: n.tag, style: style, isUrgent: isUrgent)),
                              const SizedBox(width: 8),
                              Text(
                                DateFormatter.timeAgo(n.createdAt),
                                style: AppTextStyles.bodyLarge,
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(n.title, style: AppTextStyles.headlineSmall),
                          if (n.body.trim().isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              n.body,
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                          if (n.slotTime != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              '${DateFormatter.dayLabel(n.slotTime!)}, ${DateFormatter.timeNoPad(n.slotTime!)}',
                              style: AppTextStyles.titleLarge.copyWith(
                                  color: AppColors.primaryLight),
                            ),
                          ],
                          ..._buildActions(n),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildActions(NotificationModel n) {
    final List<Widget> buttons;
    switch (n.type) {
      case NotificationType.liveQueue:
        buttons = [
          _ActionButton(
            label: n.location ?? 'Room',
            icon: Icons.meeting_room_outlined,
            filled: true,
            onTap: onLocationTap,
          ),
          _ActionButton(
            label: 'Map',
            icon: Icons.map_outlined,
            onTap: onMapTap,
          ),
        ];
        break;
      case NotificationType.waitlist:
        buttons = [
          _ActionButton(
            label: 'Claim Slot',
            trailingIcon: Icons.arrow_forward,
            filled: true,
            onTap: onClaim,
          ),
          _ActionButton(label: 'Pass', onTap: onPass),
        ];
        break;
      case NotificationType.reminder:
        buttons = [
          _ActionButton(
            label: 'Map',
            icon: Icons.map_outlined,
            onTap: onMapTap,
          ),
        ];
        break;
      case NotificationType.record:
        buttons = [];
        break;
    }

    if (buttons.isEmpty) return [];
    return [
      const SizedBox(height: 12),
      Wrap(spacing: 8, runSpacing: 8, children: buttons),
    ];
  }
}

class _TypeStyle {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final Color tagBg;
  final Color tagColor;

  const _TypeStyle({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.tagBg,
    required this.tagColor,
  });

  static _TypeStyle of(NotificationType type) {
    switch (type) {
      case NotificationType.liveQueue:
        return _TypeStyle(
          icon: Icons.notifications_active,
          iconBg: AppColors.error.withValues(alpha: 0.12),
          iconColor: AppColors.error,
          tagBg: AppColors.error.withValues(alpha: 0.12),
          tagColor: AppColors.error,
        );
      case NotificationType.waitlist:
        return const _TypeStyle(
          icon: Icons.bolt_outlined,
          iconBg: AppColors.roleSwitcherBg,
          iconColor: AppColors.primaryMedium,
          tagBg: AppColors.roleSwitcherBg,
          tagColor: AppColors.primaryMedium,
        );
      case NotificationType.reminder:
        return _TypeStyle(
          icon: Icons.access_time,
          iconBg: AppColors.primaryLight.withValues(alpha: 0.25),
          iconColor: AppColors.primaryMedium,
          tagBg: AppColors.surfaceGrayBlue,
          tagColor: AppColors.textSecondary,
        );
      case NotificationType.record:
        return _TypeStyle(
          icon: Icons.medical_services_outlined,
          iconBg: AppColors.success.withValues(alpha: 0.12),
          iconColor: AppColors.primaryMedium,
          tagBg: AppColors.success.withValues(alpha: 0.12),
          tagColor: AppColors.primaryMedium,
        );
    }
  }
}

class _IconBox extends StatelessWidget {
  final _TypeStyle style;
  final bool showDot;
  final bool isUrgent;

  const _IconBox({
    required this.style,
    required this.showDot,
    required this.isUrgent,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: style.iconBg,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Icon(style.icon, color: style.iconColor, size: 34),
        ),
        if (showDot)
          Positioned(
            top: -4,
            right: -4,
            child: Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: isUrgent ? AppColors.error : AppColors.primaryMedium,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.surfaceWhite, width: 2),
              ),
            ),
          ),
      ],
    );
  }
}

class _TagPill extends StatelessWidget {
  final String text;
  final _TypeStyle style;
  final bool isUrgent;

  const _TagPill({
    required this.text,
    required this.style,
    required this.isUrgent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: style.tagBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isUrgent) ...[
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: style.tagColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              isUrgent ? text.toUpperCase() : text,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.bodyLarge.copyWith(
                color: style.tagColor,
                fontWeight: isUrgent ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final IconData? trailingIcon;
  final bool filled;
  final VoidCallback onTap;

  const _ActionButton({
    required this.label,
    required this.onTap,
    this.icon,
    this.trailingIcon,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context) {
    final fg = filled ? AppColors.surfaceWhite : AppColors.textSecondary;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: BoxDecoration(
          color: filled ? AppColors.primaryMedium : AppColors.roleSwitcherBg,
          borderRadius: BorderRadius.circular(28),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 20, color: fg),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: AppTextStyles.titleLarge.copyWith(
                fontWeight: FontWeight.w500,
                color: fg,
              ),
            ),
            if (trailingIcon != null) ...[
              const SizedBox(width: 6),
              Icon(trailingIcon, size: 20, color: fg),
            ],
          ],
        ),
      ),
    );
  }
}