import 'package:flutter/material.dart';

import '../../features/auth/views/register_screen.dart';
import '../../features/auth/views/welcome_screen.dart';
import '../../features/booking/views/confirmed_appointment_view.dart';
import '../../features/booking/views/select_appointment_view.dart';
import '../../features/doctor_main_layout/views/doctor_main_layout_screen.dart';
import '../../features/doctor_profile/views/doctor_profile_screen.dart';
import '../../features/doctor_profile/views/edit_doctor_screen.dart';
import '../../features/forget_password/views/forgot_password_screen.dart';
import '../../features/forget_password/views/password_changed_screen.dart';
import '../../features/forget_password/views/set_new_password_screen.dart';
import '../../features/forget_password/views/verify_code_screen.dart';
import '../../features/notifications/views/patient_notifications_view.dart';
import '../../features/patient_home/views/patient_home_screen.dart';
import '../../features/patient_profile/views/edit_patient_screen.dart';
import '../../features/patient_profile/views/patient_profile_screen.dart';
import '../../features/prescriptions_uploads/screens/record_screen.dart';
import '../../features/prescriptions_uploads/screens/write_prescription_screen.dart';
import '../../features/records/data/models/patient.dart';
import '../../features/records/views/active_consultation_screen.dart';
import '../../features/splash/splash_screen.dart';
import '../utils/validators.dart';
import 'app_routes.dart';

class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final arguments = settings.arguments;
    if ((settings.name == AppRoutes.activeConsultation ||
            settings.name == AppRoutes.writePrescription) &&
        arguments is! Patient) {
      return _invalid(
        settings,
        'Select a patient from the queue or records first.',
      );
    }
    if (settings.name == AppRoutes.verifyCode &&
        (arguments is! String ||
            AppValidators.validateEmail(arguments) != null)) {
      return _invalid(settings, 'Start password reset from the login screen.');
    }
    if (settings.name == AppRoutes.resetPassword &&
        (arguments is! String || arguments.trim().isEmpty)) {
      return _invalid(settings, 'Verify your password reset link first.');
    }
    if (settings.name == AppRoutes.confirmedAppointment && arguments != null) {
      if (arguments is! Map<String, dynamic> ||
          (arguments['doctorName'] != null &&
              arguments['doctorName'] is! String) ||
          (arguments['specialty'] != null &&
              arguments['specialty'] is! String) ||
          (arguments['location'] != null && arguments['location'] is! String) ||
          (arguments['appointmentTime'] != null &&
              arguments['appointmentTime'] is! DateTime)) {
        return _invalid(
          settings,
          'Select an appointment before viewing its confirmation.',
        );
      }
    }
    switch (settings.name) {
      case AppRoutes.splash:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const SplashScreen(),
        );
      case AppRoutes.welcome:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const WelcomeScreen(),
        );
      case AppRoutes.register:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const RegisterScreen(),
        );
      case AppRoutes.patientHome:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const PatientHomeScreen(),
        );
      case AppRoutes.patientProfile:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const PatientProfileScreen(),
        );
      case AppRoutes.editPatient:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const EditPatientScreen(),
        );
      case AppRoutes.doctorProfile:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const DoctorProfileScreen(),
        );
      case AppRoutes.doctorMainLayout:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const DoctorMainLayoutScreen(),
        );
      case AppRoutes.editDoctor:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const EditDoctorScreen(),
        );
      case AppRoutes.selectAppointment:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const SelectAppointmentView(),
        );
      case AppRoutes.confirmedAppointment:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => ConfirmedAppointmentView(
            doctorName: args?['doctorName'] ?? 'Dr. Jane Smith',
            specialty: args?['specialty'] ?? 'General & Internal Medicine',
            location: args?['location'] ?? 'West Wing, Suite 4B',
            appointmentTime: args?['appointmentTime'] ?? DateTime.now(),
          ),
        );
      case AppRoutes.patientNotifications:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const PatientNotificationsView(),
        );
      case AppRoutes.forgotPassword:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const ForgotPasswordScreen(),
        );
      case AppRoutes.verifyCode:
        final email = settings.arguments as String? ?? '';
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => VerifyCodeScreen(email: email),
        );
      case AppRoutes.resetPassword:
        final resetToken = settings.arguments as String? ?? '';
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => SetNewPasswordScreen(resetToken: resetToken),
        );
      case AppRoutes.passwordChanged:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const PasswordChangedScreen(),
        );
      case AppRoutes.activeConsultation:
        final patient = settings.arguments as Patient;
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => ActiveConsultationScreen(patient: patient),
        );
      case AppRoutes.patientRecordsUploads:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const RecordsScreen(),
        );
      case AppRoutes.writePrescription:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) =>
              WritePrescriptionScreen(patient: settings.arguments as Patient),
        );
      default:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => Scaffold(
            body: Center(child: Text('No route defined for ${settings.name}')),
          ),
        );
    }
  }

  static Route<dynamic> _invalid(RouteSettings settings, String message) {
    return MaterialPageRoute(
      settings: settings,
      builder: (_) => Scaffold(
        appBar: AppBar(title: const Text('Unable to open screen')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(message),
          ),
        ),
      ),
    );
  }
}
