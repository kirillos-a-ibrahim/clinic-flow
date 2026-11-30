import 'package:clinicflow/core/routing/app_router.dart';
import 'package:clinicflow/core/routing/app_routes.dart';
import 'package:clinicflow/core/theme/app_theme.dart';
import 'package:clinicflow/features/auth/views/welcome_screen.dart';
import 'package:clinicflow/features/forget_password/views/password_changed_screen.dart';
import 'package:clinicflow/features/patient_home/views/patient_home_screen.dart';
import 'package:clinicflow/features/patient_profile/views/patient_profile_screen.dart';
import 'package:clinicflow/features/prescriptions_uploads/screens/record_screen.dart';
import 'package:clinicflow/features/booking/views/select_appointment_view.dart';
import 'package:clinicflow/features/booking/views/confirmed_appointment_view.dart';
import 'package:clinicflow/features/prescriptions_uploads/screens/write_prescription_screen.dart';
import 'package:clinicflow/features/records/data/models/patient.dart';
import 'package:clinicflow/features/records/views/active_consultation_screen.dart';
import 'package:clinicflow/features/records_directory/views/doctor_queue_screen.dart';
import 'package:clinicflow/features/records_directory/views/doctor_records_screen.dart';
import 'package:clinicflow/features/records_directory/widgets/patient_record_card.dart';
import 'package:clinicflow/features/records_directory/widgets/next_patient_hero_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

const selectedPatient = Patient(
  id: 'test-patient',
  code: 'TEST',
  name: 'Selected Patient',
  age: 45,
  gender: 'Not recorded',
  bloodType: 'B+',
);

Future<void> mount(
  WidgetTester tester,
  Widget screen, {
  Size viewport = const Size(390, 844),
}) async {
  tester.view.physicalSize = viewport;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final theme = AppTheme.lightTheme;
  for (final weight in [
    FontWeight.w400,
    FontWeight.w500,
    FontWeight.w600,
    FontWeight.w700,
  ]) {
    GoogleFonts.plusJakartaSans(fontWeight: weight);
  }
  await tester.runAsync(() => GoogleFonts.pendingFonts());
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(390, 844),
      child: MaterialApp(
        theme: theme,
        home: screen,
        onGenerateRoute: AppRouter.onGenerateRoute,
      ),
    ),
  );
  await tester.runAsync(() => GoogleFonts.pendingFonts());
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets(
    'booking confirmation reaches integrated records without leaving booking in the back stack',
    (tester) async {
      await mount(tester, const PatientHomeScreen());
      final navigator = Navigator.of(
        tester.element(find.byType(PatientHomeScreen)),
      );
      navigator.pushNamed(AppRoutes.selectAppointment);
      await tester.pumpAndSettle();
      navigator.pushNamed(
        AppRoutes.confirmedAppointment,
        arguments: {
          'doctorName': 'Selected Doctor',
          'specialty': 'General',
          'location': 'Clinic',
          'appointmentTime': DateTime(2026, 12, 1),
        },
      );
      await tester.pumpAndSettle();
      expect(find.byType(ConfirmedAppointmentView), findsOneWidget);
      await tester.tap(find.text('Records'));
      await tester.pumpAndSettle();
      expect(find.byType(RecordsScreen), findsOneWidget);
      expect(navigator.canPop(), isFalse);
      expect(find.text('Records screen is not connected yet'), findsNothing);
    },
  );

  testWidgets(
    'patient tabs reach records and profile; booking returns to its originating tab',
    (tester) async {
      await mount(tester, const PatientHomeScreen());
      expect(tester.takeException(), isNull, reason: 'Patient home layout');
      await tester.tap(find.text('Records'));
      await tester.pumpAndSettle();
      expect(find.byType(RecordsScreen), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'Records layout');
      await tester.tap(find.text('Appointments'));
      await tester.pumpAndSettle();
      expect(find.byType(SelectAppointmentView), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'Booking layout');
      Navigator.of(tester.element(find.byType(SelectAppointmentView))).pop();
      await tester.pumpAndSettle();
      expect(find.byType(RecordsScreen), findsOneWidget);
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(find.byType(PatientProfileScreen), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'Profile layout');
    },
  );

  testWidgets(
    'prescription editor keeps selected patient and records only an explicit draft',
    (tester) async {
      await mount(
        tester,
        const WritePrescriptionScreen(patient: selectedPatient),
      );
      expect(find.text('Selected Patient'), findsOneWidget);
      expect(find.text('Draft only - not delivered'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Medication draft');
      await tester.tap(find.text('Add to Draft'));
      await tester.pumpAndSettle();
      expect(find.text('Medication draft'), findsOneWidget);
      expect(
        find.text('Added to this draft only. Nothing has been sent.'),
        findsOneWidget,
      );
      expect(find.text('Prescription sent to patient'), findsNothing);
    },
  );

  test('all team route names and arguments are retained in RouteSettings', () {
    final routes = <String, Object?>{
      AppRoutes.splash: null,
      AppRoutes.welcome: null,
      AppRoutes.register: null,
      AppRoutes.patientHome: null,
      AppRoutes.patientProfile: null,
      AppRoutes.editPatient: null,
      AppRoutes.doctorProfile: null,
      AppRoutes.doctorMainLayout: null,
      AppRoutes.editDoctor: null,
      AppRoutes.selectAppointment: null,
      AppRoutes.confirmedAppointment: {
        'doctorName': 'Selected Doctor',
        'specialty': 'General',
        'location': 'Clinic',
        'appointmentTime': DateTime(2026, 12, 1),
      },
      AppRoutes.patientNotifications: null,
      AppRoutes.forgotPassword: null,
      AppRoutes.verifyCode: 'patient@example.com',
      AppRoutes.resetPassword: 'opaque-token',
      AppRoutes.passwordChanged: null,
      AppRoutes.activeConsultation: selectedPatient,
      AppRoutes.patientRecordsUploads: null,
      AppRoutes.writePrescription: selectedPatient,
    };
    for (final entry in routes.entries) {
      final settings = RouteSettings(name: entry.key, arguments: entry.value);
      expect(
        AppRouter.onGenerateRoute(settings).settings,
        same(settings),
        reason: entry.key,
      );
    }
  });

  testWidgets(
    'records open the selected patient, carry it to the editor, and return',
    (tester) async {
      await mount(tester, const DoctorRecordsScreen());
      final card = find.widgetWithText(PatientRecordCard, 'Elena Rostova');
      await tester.tap(card);
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<ActiveConsultationScreen>(
              find.byType(ActiveConsultationScreen),
            )
            .patient
            .name,
        'Elena Rostova',
      );
      await tester.tap(find.text('Create New Prescription'));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<WritePrescriptionScreen>(
              find.byType(WritePrescriptionScreen),
            )
            .patient
            .name,
        'Elena Rostova',
      );
      expect(find.text('Anna Smith'), findsNothing);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(ActiveConsultationScreen), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(DoctorRecordsScreen), findsOneWidget);
      expect(find.byType(PatientRecordCard), findsNWidgets(5));
    },
  );

  testWidgets(
    'calling next opens the called patient and preserves queue advancement on back',
    (tester) async {
      await mount(tester, const DoctorQueueScreen());
      final hero = tester.widget<NextPatientHeroCard>(
        find.byType(NextPatientHeroCard),
      );
      hero.onCallNextTap!();
      await tester.pumpAndSettle();
      final consultation = tester.widget<ActiveConsultationScreen>(
        find.byType(ActiveConsultationScreen),
      );
      expect(consultation.patient.name, 'Mark Davies');
      expect(consultation.patient.isActiveConsultation, isTrue);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<NextPatientHeroCard>(find.byType(NextPatientHeroCard))
            .patientName,
        'Anna Smith',
      );
    },
  );

  testWidgets('login reaches forgot-password and back returns to login', (
    tester,
  ) async {
    await mount(tester, const WelcomeScreen());
    await tester.ensureVisible(find.text('Forgot Password?'));
    await tester.tap(find.text('Forgot Password?'));
    await tester.pumpAndSettle();
    expect(find.text('Forgot password'), findsOneWidget);
    Navigator.of(tester.element(find.text('Forgot password'))).pop();
    await tester.pumpAndSettle();
    expect(find.byType(WelcomeScreen), findsOneWidget);
  });

  testWidgets('success returns to login and clears the recovery stack', (
    tester,
  ) async {
    await mount(tester, const PasswordChangedScreen());
    await tester.tap(find.text('Continue to Login'));
    await tester.pumpAndSettle();
    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect(
      Navigator.of(tester.element(find.byType(WelcomeScreen))).canPop(),
      isFalse,
    );
  });

  testWidgets(
    'missing patient arguments show an actionable error instead of another patient',
    (tester) async {
      await mount(tester, const Scaffold(body: Text('Root')));
      final context = tester.element(find.text('Root'));
      Navigator.pushNamed(context, AppRoutes.activeConsultation);
      await tester.pumpAndSettle();
      expect(
        find.text('Select a patient from the queue or records first.'),
        findsOneWidget,
      );
      expect(find.byType(ActiveConsultationScreen), findsNothing);
    },
  );

  testWidgets(
    'malformed appointment and recovery arguments do not throw type errors',
    (tester) async {
      await mount(tester, const Scaffold(body: Text('Root')));
      for (final route in [
        AppRoutes.confirmedAppointment,
        AppRoutes.verifyCode,
        AppRoutes.resetPassword,
      ]) {
        final context = tester.element(find.text('Root'));
        Navigator.pushNamed(context, route, arguments: 42);
        await tester.pumpAndSettle();
        expect(find.text('Unable to open screen'), findsOneWidget);
        expect(tester.takeException(), isNull);
        Navigator.of(tester.element(find.text('Unable to open screen'))).pop();
        await tester.pumpAndSettle();
      }
    },
  );
}
