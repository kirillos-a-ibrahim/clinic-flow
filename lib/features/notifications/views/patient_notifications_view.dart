import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../controller/cubit/notifications_cubit.dart';
import '../controller/cubit/notifications_state.dart';
import '../widgets/notification_card.dart';
import '../widgets/notification_filter_chips.dart';

class PatientNotificationsView extends StatelessWidget {
  const PatientNotificationsView({super.key});

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => NotificationsCubit(),
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        appBar: _buildAppBar(context),
        body: BlocBuilder<NotificationsCubit, NotificationsState>(
          builder: (context, state) {
            final cubit = context.read<NotificationsCubit>();
            final items = state.filtered;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
                  child: Row(
                    children: [
                      if (state.hasUnread) ...[
                        Container(
                          width: 12,
                          height: 12,
                          decoration: const BoxDecoration(
                            color: AppColors.error,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],
                      Expanded(
                        child: Text('Activity Updates',
                            style: AppTextStyles.headlineMedium),
                      ),
                      GestureDetector(
                        onTap: cubit.markAllRead,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 18, vertical: 12),
                          decoration: BoxDecoration(
                            color: AppColors.roleSwitcherBg,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Text(
                            'Mark all read',
                            style: AppTextStyles.titleLarge.copyWith(
                                color: AppColors.primaryMedium),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                NotificationFilterChips(
                  selected: state.filter,
                  countFor: state.countFor,
                  onSelected: cubit.selectFilter,
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: state.isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : items.isEmpty
                      ? Center(
                    child: Text(
                      state.errorMessage ?? 'No notifications',
                      style: AppTextStyles.bodyLarge,
                    ),
                  )
                      : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                    itemCount: items.length,
                    separatorBuilder: (_, _) =>
                    const SizedBox(height: 16),
                    itemBuilder: (context, i) {
                      final n = items[i];
                      return NotificationCard(
                        notification: n,
                        onTap: () => cubit.markRead(n.id),
                        onLocationTap: () => _showMessage(
                            context, 'Location screen is not connected yet'),
                        onMapTap: () => _showMessage(
                            context, 'Map screen is not connected yet'),
                        onClaim: () async {
                          final messenger = ScaffoldMessenger.of(context);
                          final error = await cubit.claimSlot(n.id);
                          messenger
                            ..hideCurrentSnackBar()
                            ..showSnackBar(SnackBar(
                                content: Text(error ?? 'Slot claimed')));
                        },
                        onPass: () async {
                          final messenger = ScaffoldMessenger.of(context);
                          final error = await cubit.passSlot(n.id);
                          messenger
                            ..hideCurrentSnackBar()
                            ..showSnackBar(SnackBar(
                                content: Text(error ?? 'Slot passed')));
                        },
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: false,
      centerTitle: false,
      toolbarHeight: 72,
      scrolledUnderElevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () => Navigator.maybePop(context),
      ),
      titleSpacing: 0,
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
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('ClinicFlow', style: AppTextStyles.headlineMedium),
              Text('Notifications', style: AppTextStyles.bodyLarge),
            ],
          ),
        ],
      ),
      actions: [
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