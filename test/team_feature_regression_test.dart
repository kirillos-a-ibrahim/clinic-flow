import 'package:clinicflow/features/booking/controller/cubit/booking_cubit.dart';
import 'package:clinicflow/features/booking/views/select_appointment_view.dart';
import 'package:clinicflow/features/booking/views/confirmed_appointment_view.dart';
import 'package:clinicflow/features/booking/widgets/date_selector.dart';
import 'package:clinicflow/features/booking/widgets/time_slot_card.dart';
import 'package:clinicflow/features/doctor_main_layout/views/doctor_main_layout_screen.dart';
import 'package:clinicflow/features/doctor_main_layout/widgets/doctor_bottom_nav_bar.dart';
import 'package:clinicflow/features/doctor_profile/views/doctor_profile_screen.dart';
import 'package:clinicflow/features/doctor_profile/views/edit_doctor_screen.dart';
import 'package:clinicflow/features/patient_profile/views/edit_patient_screen.dart';
import 'package:clinicflow/features/patient_profile/views/patient_profile_screen.dart';
import 'package:clinicflow/features/notifications/controller/cubit/notifications_cubit.dart';
import 'package:clinicflow/features/notifications/controller/cubit/notifications_state.dart';
import 'package:clinicflow/features/notifications/views/patient_notifications_view.dart';
import 'package:clinicflow/features/records_directory/views/doctor_records_screen.dart';
import 'package:clinicflow/features/records_directory/views/doctor_queue_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'feature_navigation_test.dart' show mount;

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets(
    'doctor layout retains queue, directory, and profile across tabs',
    (tester) async {
      await mount(
        tester,
        const DoctorMainLayoutScreen(),
        viewport: const Size(360, 804),
      );
      final nav = tester.widget<DoctorBottomNavBar>(
        find.byType(DoctorBottomNavBar),
      );
      expect(find.byType(DoctorQueueScreen).hitTestable(), findsOneWidget);
      nav.onTap(1);
      await tester.pumpAndSettle();
      expect(find.byType(DoctorRecordsScreen).hitTestable(), findsOneWidget);
      nav.onTap(2);
      await tester.pumpAndSettle();
      expect(find.byType(DoctorProfileScreen).hitTestable(), findsOneWidget);
      nav.onTap(0);
      await tester.pumpAndSettle();
      expect(find.text('CALL NEXT: Mark Davies'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'patient profile opens its existing edit form and returns on cancel',
    (tester) async {
      await mount(
        tester,
        const PatientProfileScreen(),
        viewport: const Size(360, 804),
      );
      await tester.ensureVisible(find.text('Edit Profile'));
      await tester.tap(find.text('Edit Profile'));
      await tester.pumpAndSettle();
      expect(find.byType(EditPatientScreen), findsOneWidget);
      expect(find.byType(TextFormField), findsWidgets);
      await tester.ensureVisible(find.text('Cancel'));
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.byType(PatientProfileScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'doctor profile opens its existing edit form and returns on cancel',
    (tester) async {
      await mount(
        tester,
        const DoctorProfileScreen(),
        viewport: const Size(360, 804),
      );
      await tester.ensureVisible(find.text('Edit Profile'));
      await tester.tap(find.text('Edit Profile'));
      await tester.pumpAndSettle();
      expect(find.byType(EditDoctorScreen), findsOneWidget);
      expect(find.byType(TextFormField), findsWidgets);
      await tester.ensureVisible(find.text('Cancel'));
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.byType(DoctorProfileScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'booking carries the selected future slot into confirmation and back',
    (tester) async {
      await mount(
        tester,
        const SelectAppointmentView(),
        viewport: const Size(360, 804),
      );
      final cubit = tester
          .element(find.byType(DateSelector))
          .read<BookingCubit>();
      cubit.selectDate(DateTime.now().add(const Duration(days: 2)));
      await tester.pumpAndSettle();
      final card = tester
          .widgetList<TimeSlotCard>(find.byType(TimeSlotCard))
          .firstWhere((card) => !card.slot.isBooked);
      await tester.ensureVisible(find.byWidget(card));
      await tester.tap(find.byWidget(card));
      await tester.pumpAndSettle();
      expect(cubit.state.selectedSlot, card.slot.time);
      await tester.tap(find.text('Confirm Appointment'));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<ConfirmedAppointmentView>(
              find.byType(ConfirmedAppointmentView),
            )
            .appointmentTime,
        card.slot.time,
      );
      final context = tester.element(find.byType(ConfirmedAppointmentView));
      Navigator.pop(context);
      await tester.pumpAndSettle();
      expect(cubit.state.selectedSlot, card.slot.time);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'notifications filter and mark existing demo notifications read at phone size',
    (tester) async {
      await mount(
        tester,
        const PatientNotificationsView(),
        viewport: const Size(360, 804),
      );
      await tester.tap(find.text('Urgent'));
      await tester.pumpAndSettle();
      expect(find.text("It's Your Turn"), findsOneWidget);
      expect(find.text('Earlier Slot Freed Up'), findsNothing);
      await tester.tap(find.text('Mark all read'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  test(
    'booking windows preserve date selection and clear a stale selected slot',
    () async {
      final cubit = BookingCubit();
      addTearDown(cubit.close);
      final initialDay = cubit.state.today;
      cubit.selectDate(initialDay.add(const Duration(days: 2)));
      cubit.selectSlot(
        cubit.state.slots.firstWhere((slot) => !slot.isBooked).time,
      );
      expect(cubit.state.selectedSlot, isNotNull);
      cubit.nextWeek();
      expect(cubit.state.windowStart, initialDay.add(const Duration(days: 7)));
      expect(cubit.state.selectedSlot, isNull);
      cubit.previousWeek();
      cubit.previousWeek();
      expect(cubit.state.windowStart, initialDay);
    },
  );

  test(
    'notification demo state supports filtering, reading, claim, and pass',
    () async {
      final cubit = NotificationsCubit();
      addTearDown(cubit.close);
      expect(cubit.state.items, hasLength(4));
      cubit.selectFilter(NotificationFilter.records);
      expect(cubit.state.filtered.single.type, NotificationType.record);
      cubit.markAllRead();
      expect(cubit.state.hasUnread, isFalse);
      final first = cubit.state.items.first.id;
      cubit.claimSlot(first);
      expect(cubit.state.items, hasLength(3));
      cubit.passSlot(cubit.state.items.first.id);
      expect(cubit.state.items, hasLength(2));
    },
  );
}
