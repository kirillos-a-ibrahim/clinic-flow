import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../controller/cubit/booking_cubit.dart';
import '../controller/cubit/booking_state.dart';
import '../widgets/booking_bottom_bar.dart';
import '../widgets/date_selector.dart';
import '../widgets/doctor_info_card.dart';
import '../widgets/time_slot_card.dart';

class SelectAppointmentView extends StatelessWidget {
  final String? doctorId;

  final String? rescheduleAppointmentId;
  // TODO: الغرفة والتقييم مش موجودين في Firestore (collection doctors).
  final String location;
  final double rating;

  const SelectAppointmentView({
    super.key,
    this.doctorId,
    this.rescheduleAppointmentId,
    this.location = 'West Wing, Suite 4B',
    this.rating = 4.9,
  });

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _onConfirm(
      BuildContext context,
      BookingCubit cubit,
      BookingState state,
      ) async {
    final slot = state.selectedSlot!;
    final doctorName = state.doctorName;
    final specialty = state.specialty;

    final error = await cubit.confirmBooking();
    if (!context.mounted) return;

    if (error != null) {
      _showMessage(context, error);
      return;
    }
    if (rescheduleAppointmentId != null) {
      Navigator.pop(context, true); 
      return;
    }
    Navigator.pushNamed(
      context,
      AppRoutes.confirmedAppointment,
      arguments: {
        'doctorName': doctorName,
        'specialty': specialty,
        'location': location,
        'appointmentTime': slot,
        'appointmentId': cubit.lastAppointmentId,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => BookingCubit(
        doctorId: doctorId,
        rescheduleAppointmentId: rescheduleAppointmentId,
      ),
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        appBar: _buildAppBar(context),
        body: BlocConsumer<BookingCubit, BookingState>(
          listenWhen: (prev, curr) =>
          prev.errorMessage != curr.errorMessage &&
              curr.errorMessage != null,
          listener: (context, state) =>
              _showMessage(context, state.errorMessage!),
          builder: (context, state) {
            final cubit = context.read<BookingCubit>();

            return Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        DoctorInfoCard(
                          name: state.doctorName.isEmpty
                              ? '...'
                              : state.doctorName,
                          specialty: state.specialty,
                          location: location,
                          rating: rating,
                          imagePath: state.doctorPhoto.isEmpty
                              ? AppAssets.doctorJaneAvatar
                              : state.doctorPhoto,
                        ),
                        const SizedBox(height: 24),
                        DateSelector(
                          days: state.days,
                          selectedDate: state.selectedDate,
                          canGoPrevious: state.canGoPrevious,
                          onDateSelected: cubit.selectDate,
                          onPrevious: cubit.previousWeek,
                          onNext: cubit.nextWeek,
                        ),
                        const SizedBox(height: 24),
                        _AvailableTimesHeader(count: state.availableCount),
                        const SizedBox(height: 16),
                        if (state.isLoading)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 48),
                            child: Center(child: CircularProgressIndicator()),
                          )
                        else if (state.slots.isEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 48),
                            child: Center(
                              child: Text('No times available',
                                  style: AppTextStyles.bodyLarge),
                            ),
                          )
                        else
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: state.slots.length,
                            gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 16,
                              crossAxisSpacing: 16,
                              mainAxisExtent: 84,
                            ),
                            itemBuilder: (context, i) {
                              final slot = state.slots[i];
                              return TimeSlotCard(
                                slot: slot,
                                isSelected: state.selectedSlot == slot.time,
                                onTap: () => cubit.selectSlot(slot.time),
                              );
                            },
                          ),
                      ],
                    ),
                  ),
                ),
                BookingBottomBar(
                  selectedDateTime: state.selectedSlot,
                  onConfirm: (state.selectedSlot == null || state.isSubmitting)
                      ? null
                      : () => _onConfirm(context, cubit, state),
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
              Text('ClinicFlow', style: AppTextStyles.bodyMedium),
              Text('Appointment', style: AppTextStyles.headlineSmall),
            ],
          ),
        ],
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: ClipOval(
            child: Image.asset(
              AppAssets.patientAnnaSmith,
              width: 44,
              height: 44,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const CircleAvatar(
                radius: 22,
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

class _AvailableTimesHeader extends StatelessWidget {
  final int count;

  const _AvailableTimesHeader({required this.count});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.access_time, color: AppColors.primaryMedium),
        const SizedBox(width: 8),
        Text('Available Times', style: AppTextStyles.headlineMedium),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.roleSwitcherBg,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text('$count Available', style: AppTextStyles.bodyLarge),
        ),
      ],
    );
  }
}