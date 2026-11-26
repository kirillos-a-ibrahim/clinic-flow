import 'package:clinicflow/features/records_directory/cubit/records_directory_cubit.dart';
import 'package:clinicflow/features/records_directory/cubit/records_directory_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('RecordsDirectoryCubit', () {
    late RecordsDirectoryCubit cubit;

    setUp(() {
      cubit = RecordsDirectoryCubit();
    });

    tearDown(() {
      cubit.close();
    });

    test('initial state is RecordsDirectoryInitial', () {
      expect(cubit.state, isA<RecordsDirectoryInitial>());
    });

    test('getPatients emits RecordsDirectoryLoaded with 5 patients', () {
      cubit.getPatients();
      expect(cubit.state, isA<RecordsDirectoryLoaded>());
      final loaded = cubit.state as RecordsDirectoryLoaded;
      expect(loaded.patients.length, 5);
    });

    test('searchPatients filters by patient name', () {
      cubit.getPatients();
      cubit.searchPatients('Anna');
      final loaded = cubit.state as RecordsDirectoryLoaded;
      expect(loaded.patients.length, 1);
      expect(loaded.patients.first['name'], 'Anna Smith');
    });

    test('searchPatients filters by blood group', () {
      cubit.getPatients();
      cubit.searchPatients('O+');
      final loaded = cubit.state as RecordsDirectoryLoaded;
      expect(loaded.patients.length, 1);
      expect(loaded.patients.first['name'], 'Elena Rostova');
    });

    test('searchPatients with empty string returns all patients', () {
      cubit.getPatients();
      cubit.searchPatients('Anna');
      cubit.searchPatients('');
      final loaded = cubit.state as RecordsDirectoryLoaded;
      expect(loaded.patients.length, 5);
    });

    test('getQueue emits initial queue with Mark Davies next in line', () {
      cubit.getQueue();
      expect(cubit.state, isA<RecordsDirectoryLoaded>());
      final loaded = cubit.state as RecordsDirectoryLoaded;
      expect(loaded.currentNextPatient?['name'], 'Mark Davies');
      expect(loaded.queuePatients.length, 5);
      expect(loaded.queuePatients.first['isNext'], true);
    });

    test('callNextPatient promotes Anna Smith and decreases queue count', () {
      cubit.getQueue();
      cubit.callNextPatient();
      final loaded = cubit.state as RecordsDirectoryLoaded;
      expect(loaded.currentNextPatient?['name'], 'Anna Smith');
      expect(loaded.queuePatients.length, 4);
      expect(loaded.queuePatients.first['name'], 'Anna Smith');
      expect(loaded.queuePatients.first['isNext'], true);
    });
  });
}
