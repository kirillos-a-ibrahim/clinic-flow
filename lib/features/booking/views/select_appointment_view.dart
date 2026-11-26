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
  final String doctorName;
  final String specialty;
  final String location;
  final double rating;

  const SelectAppointmentView({
    super.key,
    this.doctorName = 'Dr. Jane Smith',
    this.specialty = 'General & Internal Medicine',
    this.location = 'West Wing, Suite 4B',
    this.rating = 4.9,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => BookingCubit(),
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        appBar: _buildAppBar(context),
        body: BlocBuilder<BookingCubit, BookingState>(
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
                          name: doctorName,
                          specialty: specialty,
                          location: location,
                          rating: rating,
                          imagePath: AppAssets.doctorJaneAvatar,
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
                  onConfirm: state.selectedSlot == null
                      ? null
                      : () => Navigator.pushNamed(
                            context,
                            AppRoutes.confirmedAppointment,
                            arguments: {
                              'doctorName': doctorName,
                              'specialty': specialty,
                              'location': location,
                              'appointmentTime': state.selectedSlot!,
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