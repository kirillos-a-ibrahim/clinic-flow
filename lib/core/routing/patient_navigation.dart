import 'package:flutter/material.dart';

import 'app_routes.dart';

class PatientNavigation {
  static const _tabs = [
    AppRoutes.patientHome,
    AppRoutes.selectAppointment,
    AppRoutes.patientRecordsUploads,
    AppRoutes.patientProfile,
  ];

  static void selectTab(
    BuildContext context,
    int index,
    int currentIndex, {
    bool resetStack = false,
  }) {
    if (index < 0 || index >= _tabs.length || index == currentIndex) return;
    if (resetStack) {
      Navigator.pushNamedAndRemoveUntil(context, _tabs[index], (_) => false);
      return;
    }
    // Booking is a detail flow: Back must return to the originating tab.
    if (index == 1) {
      Navigator.pushNamed(context, _tabs[index]);
    } else {
      Navigator.pushReplacementNamed(context, _tabs[index]);
    }
  }
}
