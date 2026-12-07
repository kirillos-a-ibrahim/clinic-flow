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
import 'app_routes.dart';

class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case AppRoutes.welcome:
        return MaterialPageRoute(builder: (_) => const WelcomeScreen());
      case AppRoutes.register:
        return MaterialPageRoute(builder: (_) => const RegisterScreen());
      case AppRoutes.patientHome:
        return MaterialPageRoute(builder: (_) => const PatientHomeScreen());
      case AppRoutes.patientProfile:
        return MaterialPageRoute(builder: (_) => const PatientProfileScreen());
      case AppRoutes.editPatient:
        return MaterialPageRoute(builder: (_) => const EditPatientScreen());
      case AppRoutes.doctorProfile:
        return MaterialPageRoute(builder: (_) => const DoctorProfileScreen());
      case AppRoutes.doctorMainLayout:
        return MaterialPageRoute(
          builder: (_) => const DoctorMainLayoutScreen(),
        );
      case AppRoutes.editDoctor:
        return MaterialPageRoute(builder: (_) => const EditDoctorScreen());
      case AppRoutes.selectAppointment:
        return MaterialPageRoute(builder: (_) => const SelectAppointmentView());
      case AppRoutes.confirmedAppointment:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => ConfirmedAppointmentView(
            doctorName: args?['doctorName'] ?? 'Dr. Jane Smith',
            specialty: args?['specialty'] ?? 'General & Internal Medicine',
            location: args?['location'] ?? 'West Wing, Suite 4B',
            appointmentTime: args?['appointmentTime'] ?? DateTime.now(),
          ),
        );
      case AppRoutes.patientNotifications:
        return MaterialPageRoute(
          builder: (_) => const PatientNotificationsView(),
        );
      case AppRoutes.forgotPassword:
        return MaterialPageRoute(
          builder: (_) => const ForgotPasswordScreen(),
        );
      case AppRoutes.verifyCode:
        final email = settings.arguments as String? ?? '';
        return MaterialPageRoute(
          builder: (_) => VerifyCodeScreen(email: email),
        );
      case AppRoutes.resetPassword:
        final resetToken = settings.arguments as String? ?? '';
        return MaterialPageRoute(
          builder: (_) => SetNewPasswordScreen(resetToken: resetToken),
        );
      case AppRoutes.passwordChanged:
        return MaterialPageRoute(
          builder: (_) => const PasswordChangedScreen(),
        );
      case AppRoutes.activeConsultation:
        final patient = settings.arguments is Patient
            ? settings.arguments as Patient
            : const Patient(
                id: '',
                code: '',
                name: 'Patient',
                age: 0,
                bloodType: '--',
              );
        return MaterialPageRoute(
          builder: (_) => ActiveConsultationScreen(patient: patient),
        );
      case AppRoutes.patientRecordsUploads:
        return MaterialPageRoute(builder: (_) => const RecordsScreen());
      case AppRoutes.writePrescription:
        if (settings.arguments is Map<String, dynamic>) {
          final args = settings.arguments as Map<String, dynamic>;
          final rawMeds = args['initialMedications'];
          return MaterialPageRoute(
            builder: (_) => WritePrescriptionScreen(
              patientId: (args['patientId'] ?? '').toString(),
              recordId: args['recordId'] as String?,
              initialMedications: rawMeds is List
                  ? rawMeds.map((e) => e.toString()).toList()
                  : null,
            ),
          );
        }
        final patientId =
            settings.arguments is String ? settings.arguments as String : '';

        return MaterialPageRoute(
          builder: (_) => WritePrescriptionScreen(patientId: patientId),
        );
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('No route defined for ${settings.name}'),
            ),
          ),
        );
    }
  }
}
