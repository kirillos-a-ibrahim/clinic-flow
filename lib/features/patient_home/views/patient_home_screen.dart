import '../../../core/routing/patient_navigation.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../cubit/patient_home_cubit.dart';
import '../widgets/doctor_card.dart';
import '../widgets/patient_header.dart';
import '../widgets/patient_nav_bar.dart';
import '../widgets/upcoming_visit_card.dart';

class PatientHomeScreen extends StatelessWidget {
  const PatientHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => PatientHomeCubit(),
      child: BlocBuilder<PatientHomeCubit, PatientHomeState>(
        builder: (context, state) {
          final cubit = context.read<PatientHomeCubit>();

          return Scaffold(
            backgroundColor: AppColors.scaffoldBackground,
            body: SafeArea(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PatientHeader(
                      onProfileTap: () {
                        Navigator.pushNamed(context, AppRoutes.patientProfile);
                      },
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: Column(
                        children: [
                          DoctorCard(isAvailable: cubit.isAvailable),
                          SizedBox(height: 24.h),
                          const UpcomingVisitCard(),
                          SizedBox(height: 24.h),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            bottomNavigationBar: PatientNavBar(
              currentIndex: cubit.currentIndex,
              onTap: (index) => PatientNavigation.selectTab(
                context,
                index,
                cubit.currentIndex,
              ),
            ),
          );
        },
      ),
    );
  }
}
