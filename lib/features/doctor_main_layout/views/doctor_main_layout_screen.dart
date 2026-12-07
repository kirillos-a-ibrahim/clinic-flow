import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_colors.dart';
import '../../doctor_profile/views/doctor_profile_screen.dart';
import '../../records_directory/views/doctor_queue_screen.dart';
import '../../records_directory/views/doctor_records_screen.dart';
import '../cubit/doctor_main_layout_cubit.dart';
import '../widgets/doctor_bottom_nav_bar.dart';

class DoctorMainLayoutScreen extends StatelessWidget {
  const DoctorMainLayoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => DoctorMainLayoutCubit(),
      child: BlocBuilder<DoctorMainLayoutCubit, DoctorMainLayoutState>(
        builder: (context, state) {
          final cubit = context.read<DoctorMainLayoutCubit>();

          return Scaffold(
            backgroundColor: AppColors.scaffoldBackground,
            body: IndexedStack(
              index: cubit.currentIndex,
              children: const [
                DoctorQueueScreen(),
                DoctorRecordsScreen(),
                DoctorProfileScreen(),
              ],
            ),
            bottomNavigationBar: DoctorBottomNavBar(
              currentIndex: cubit.currentIndex,
              onTap: cubit.changeTab,
            ),
          );
        },
      ),
    );
  }
}
