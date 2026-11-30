import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_assets.dart';
import '../../records/data/models/patient.dart';
import 'records_directory_state.dart';

class RecordsDirectoryCubit extends Cubit<RecordsDirectoryState> {
  RecordsDirectoryCubit() : super(RecordsDirectoryInitial());

  // Dummy list for records screen
  final List<Map<String, dynamic>> _allPatients = [
    {
      'name': 'Anna Smith',
      'age': '32',
      'bloodGroup': 'A+',
      'prescriptions': 2,
      'labs': 2,
      'avatar': AppAssets.patientAnnaSmith,
      'initials': 'AS',
      'isActive': true,
    },
    {
      'name': 'Elena Rostova',
      'age': '28',
      'bloodGroup': 'O+',
      'prescriptions': 1,
      'labs': 2,
      'avatar': AppAssets.patientElenaRostova,
      'initials': 'ER',
      'isActive': false,
    },
    {
      'name': 'Mark Davies',
      'age': '45',
      'bloodGroup': 'B+',
      'prescriptions': 3,
      'labs': 1,
      'avatar': AppAssets.patientMarkDavies,
      'initials': 'MD',
      'isActive': false,
    },
    {
      'name': 'David Miller',
      'age': '50',
      'bloodGroup': 'A-',
      'prescriptions': 0,
      'labs': 1,
      'avatar': AppAssets.patientDavidMiller,
      'initials': 'DM',
      'isActive': false,
    },
    {
      'name': 'Sarah Jenkins',
      'age': '36',
      'bloodGroup': 'AB+',
      'prescriptions': 2,
      'labs': 0,
      'avatar': AppAssets.patientSarahJenkins,
      'initials': 'SJ',
      'isActive': false,
    },
  ];

  // Dummy list for queue screen (starts from first patient in queue)
  final List<Map<String, dynamic>> _queuePatients = [
    {'time': '08:30 AM', 'name': 'Mark Davies', 'isNext': true},
    {'time': '09:30 AM', 'name': 'Anna Smith', 'isNext': false},
    {'time': '10:00 AM', 'name': 'Elena Rostova', 'isNext': false},
    {'time': '10:30 AM', 'name': 'David Miller', 'isNext': false},
    {'time': '11:30 AM', 'name': 'Sarah Jenkins', 'isNext': false},
  ];

  // Current next patient in Hero card (starts with Mark Davies)
  Map<String, dynamic>? _currentHeroPatient = {
    'name': 'Mark Davies',
    'age': '45 yrs',
    'reason': 'Routine Follow-up',
    'time': '08:30 AM',
    'avatar': AppAssets.patientMarkDavies,
  };

  final Map<String, Map<String, dynamic>> _patientDetails = {
    'Mark Davies': {
      'name': 'Mark Davies',
      'age': '45 yrs',
      'reason': 'Routine Follow-up',
      'time': '08:30 AM',
      'avatar': AppAssets.patientMarkDavies,
    },
    'Anna Smith': {
      'name': 'Anna Smith',
      'age': '32 yrs',
      'reason': 'Metabolic Follow-up',
      'time': '09:30 AM',
      'avatar': AppAssets.patientAnnaSmith,
    },
    'Elena Rostova': {
      'name': 'Elena Rostova',
      'age': '28 yrs',
      'reason': 'General Consultation',
      'time': '10:00 AM',
      'avatar': AppAssets.patientElenaRostova,
    },
    'David Miller': {
      'name': 'David Miller',
      'age': '50 yrs',
      'reason': 'Cardiology Checkup',
      'time': '10:30 AM',
      'avatar': AppAssets.patientDavidMiller,
    },
    'Sarah Jenkins': {
      'name': 'Sarah Jenkins',
      'age': '36 yrs',
      'reason': 'Dermatology Follow-up',
      'time': '11:30 AM',
      'avatar': AppAssets.patientSarahJenkins,
    },
  };

  void getPatients() {
    emit(RecordsDirectoryLoading());
    emit(
      RecordsDirectoryLoaded(
        _allPatients,
        currentNextPatient: _currentHeroPatient,
        queuePatients: List.from(_queuePatients),
      ),
    );
  }

  Patient patientForName(String name, {bool? isActiveConsultation}) {
    final data = _allPatients.firstWhere((patient) => patient['name'] == name);
    return Patient.fromDirectory(
      data,
      isActiveConsultation: isActiveConsultation,
    );
  }

  void getQueue() {
    emit(RecordsDirectoryLoading());
    emit(
      RecordsDirectoryLoaded(
        _allPatients,
        currentNextPatient: _currentHeroPatient,
        queuePatients: List.from(_queuePatients),
      ),
    );
  }

  void searchPatients(String query) {
    if (query.trim().isEmpty) {
      emit(
        RecordsDirectoryLoaded(
          _allPatients,
          currentNextPatient: _currentHeroPatient,
          queuePatients: List.from(_queuePatients),
        ),
      );
      return;
    }

    final filtered = _allPatients.where((patient) {
      final name = patient['name'].toString().toLowerCase();
      final bloodGroup = patient['bloodGroup'].toString().toLowerCase();
      final search = query.toLowerCase().trim();

      return name.contains(search) || bloodGroup.contains(search);
    }).toList();

    emit(
      RecordsDirectoryLoaded(
        filtered,
        currentNextPatient: _currentHeroPatient,
        queuePatients: List.from(_queuePatients),
      ),
    );
  }

  void callNextPatient() {
    final currentIndex = _queuePatients.indexWhere((p) => p['isNext'] == true);
    if (currentIndex == -1) return;

    // Remove the current patient who was called into consultation
    _queuePatients.removeAt(currentIndex);

    // If there is another patient in the queue
    if (currentIndex < _queuePatients.length) {
      _queuePatients[currentIndex]['isNext'] = true;
      final nextName = _queuePatients[currentIndex]['name'].toString();

      _currentHeroPatient =
          _patientDetails[nextName] ??
          {
            'name': nextName,
            'age': '30 yrs',
            'reason': 'Consultation',
            'time': _queuePatients[currentIndex]['time'],
            'avatar': AppAssets.doctorJaneAvatar,
          };
    } else {
      _currentHeroPatient = null;
    }

    emit(
      RecordsDirectoryLoaded(
        _allPatients,
        currentNextPatient: _currentHeroPatient,
        queuePatients: List.from(_queuePatients),
      ),
    );
  }
}
