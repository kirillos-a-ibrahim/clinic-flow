import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/firebase_collections.dart';
import '../../../core/utils/date_formatter.dart';
import '../../records/data/models/patient.dart';
import 'records_directory_state.dart';

class RecordsDirectoryCubit extends Cubit<RecordsDirectoryState> {
  RecordsDirectoryCubit() : super(RecordsDirectoryInitial());

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _queueSubscription;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>?
      _appointmentsSubscription;

  List<Map<String, dynamic>> _allPatients = [];
  List<Map<String, dynamic>> _queuePatients = [];
  Map<String, dynamic>? _currentHeroPatient;
  List<String> _inConsultationIds = [];
  String _doctorName = 'Doctor';
  String _searchQuery = '';
  bool _isCallingNext = false;

  Future<void> getPatients() async {
    final user = _auth.currentUser;
    if (user == null) {
      emit(RecordsDirectoryError('Please sign in to view patient records.'));
      return;
    }

    emit(RecordsDirectoryLoading());

    try {
      await _loadDoctorName(user.uid);

      final results = await Future.wait([
        _firestore.collection(FirebaseCollections.patients).get(),
        _firestore.collection(FirebaseCollections.records).get(),
        _firestore
            .collection(FirebaseCollections.appointments)
            .where('doctorId', isEqualTo: user.uid)
            .where('dateKey', isEqualTo: _todayKey())
            .get(),
      ]);

      final patientsSnap = results[0];
      final recordsSnap = results[1];
      final appointmentsSnap = results[2];

      _buildPatientsList(
        patientsSnap.docs,
        recordsSnap.docs,
        appointmentsSnap.docs,
      );

      emit(
        RecordsDirectoryLoaded(
          _filterPatients(_searchQuery),
          doctorName: _doctorName,
          currentNextPatient: _currentHeroPatient,
          queuePatients: List.from(_queuePatients),
        ),
      );

      await _appointmentsSubscription?.cancel();
      _appointmentsSubscription = _firestore
          .collection(FirebaseCollections.appointments)
          .where('doctorId', isEqualTo: user.uid)
          .where('dateKey', isEqualTo: _todayKey())
          .snapshots()
          .listen(
            (snapshot) {
              _updateActiveStatuses(snapshot.docs);
              emit(
                RecordsDirectoryLoaded(
                  _filterPatients(_searchQuery),
                  doctorName: _doctorName,
                  currentNextPatient: _currentHeroPatient,
                  queuePatients: List.from(_queuePatients),
                ),
              );
            },
          );
    } catch (e) {
      emit(RecordsDirectoryError('Failed to load patient records: $e'));
    }
  }

  Future<void> getQueue() async {
    final user = _auth.currentUser;
    if (user == null) {
      emit(RecordsDirectoryError('Please sign in to view the queue.'));
      return;
    }

    emit(RecordsDirectoryLoading());

    try {
      await _loadDoctorName(user.uid);

      await _queueSubscription?.cancel();
      _queueSubscription = _firestore
          .collection(FirebaseCollections.appointments)
          .where('doctorId', isEqualTo: user.uid)
          .where('dateKey', isEqualTo: _todayKey())
          .snapshots()
          .listen(
            (snapshot) {
              _handleQueueSnapshot(snapshot.docs);
            },
            onError: (error) {
              emit(RecordsDirectoryError('Failed to load queue: $error'));
            },
          );
    } catch (e) {
      emit(RecordsDirectoryError('Failed to load queue: $e'));
    }
  }

  void searchPatients(String query) {
    _searchQuery = query;
    emit(
      RecordsDirectoryLoaded(
        _filterPatients(query),
        doctorName: _doctorName,
        currentNextPatient: _currentHeroPatient,
        queuePatients: List.from(_queuePatients),
      ),
    );
  }

  Future<void> callNextPatient() async {
    final user = _auth.currentUser;
    if (user == null || _currentHeroPatient == null || _isCallingNext) return;

    _isCallingNext = true;

    try {
      final hero = _currentHeroPatient!;
      final batch = _firestore.batch();

      for (final docId in _inConsultationIds) {
        final docRef = _firestore
            .collection(FirebaseCollections.appointments)
            .doc(docId);
        batch.update(docRef, {'status': 'completed'});
      }

      final heroRef = _firestore
          .collection(FirebaseCollections.appointments)
          .doc(hero['id'].toString());
      batch.update(heroRef, {'status': 'in_consultation'});

      final notificationRef = _firestore
          .collection(FirebaseCollections.notifications)
          .doc();
      batch.set(notificationRef, {
        'patientId': hero['patientId'],
        'doctorId': user.uid,
        'doctorName': _doctorName,
        'appointmentId': hero['id'],
        'title': "It's Your Turn!",
        'body': '$_doctorName is ready for your consultation.',
        'type': 'queue_called',
        'isRead': false,
        'createdAt': FieldValue.serverTimestamp(),
      });

      await batch.commit();
    } catch (e) {
      emit(RecordsDirectoryError('Failed to call next patient: $e'));
    } finally {
      _isCallingNext = false;
    }
  }

  Patient toPatientModel(Map<String, dynamic> data) {
    final name = (data['name'] ?? 'Patient').toString();
    final ageValue =
        int.tryParse(_parseAge(data['age']?.toString() ?? '')) ?? 0;
    final id = (data['patientId'] ?? data['id'] ?? '').toString();
    final shortCode = id.length >= 4 ? id.substring(0, 4).toUpperCase() : '0001';

    return Patient(
      id: id,
      code: 'CF-$shortCode',
      name: name,
      age: ageValue,
      gender: 'Patient',
      bloodType: (data['bloodGroup'] ?? '--').toString(),
      condition: data['reason']?.toString(),
      isActiveConsultation: data['isActive'] == true,
      consultationRoom: 'Suite 4B',
      isCoverageVerified: true,
      prescriptions: List<Prescription>.from(
        data['prescriptionItems'] ?? const <Prescription>[],
      ),
      labReports: List<LabReport>.from(
        data['labItems'] ?? const <LabReport>[],
      ),
    );
  }

  Future<void> _loadDoctorName(String uid) async {
    try {
      final doc = await _firestore
          .collection(FirebaseCollections.doctors)
          .doc(uid)
          .get();
      if (doc.exists) {
        final fullName = doc.data()?['fullName']?.toString().trim() ?? '';
        if (fullName.isNotEmpty) {
          _doctorName = fullName;
        }
      }
    } catch (_) {}
  }

  void _handleQueueSnapshot(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    final inConsultation = <String>[];
    final waitingDocs = <QueryDocumentSnapshot<Map<String, dynamic>>>[];

    for (final doc in docs) {
      final status = doc.data()['status']?.toString() ?? '';
      if (status == 'in_consultation') {
        inConsultation.add(doc.id);
      } else if (status == 'waiting') {
        waitingDocs.add(doc);
      }
    }

    waitingDocs.sort((a, b) {
      final aTs = a.data()['appointmentTime'];
      final bTs = b.data()['appointmentTime'];
      if (aTs is Timestamp && bTs is Timestamp) {
        return aTs.compareTo(bTs);
      }
      final aSlot = a.data()['timeSlot']?.toString() ?? '';
      final bSlot = b.data()['timeSlot']?.toString() ?? '';
      return aSlot.compareTo(bSlot);
    });

    _inConsultationIds = inConsultation;
    final allWaiting = List.generate(waitingDocs.length, (index) {
      final doc = waitingDocs[index];
      final data = doc.data();
      final ts = data['appointmentTime'];
      final timeText = ts is Timestamp
          ? DateFormatter.time(ts.toDate())
          : (data['timeSlot']?.toString() ?? '');
      final ageText = data['patientAge']?.toString() ?? '-- yrs';

      return {
        'id': doc.id,
        'patientId': data['patientId']?.toString() ?? '',
        'name': data['patientName']?.toString() ?? 'Patient',
        'age': ageText,
        'bloodGroup': data['patientBloodGroup']?.toString() ?? '--',
        'reason': data['reason']?.toString() ?? 'Consultation',
        'time': timeText,
        'isNext': false,
      };
    });

    _currentHeroPatient = allWaiting.isNotEmpty ? allWaiting.first : null;
    _queuePatients = allWaiting.skip(1).toList();

    emit(
      RecordsDirectoryLoaded(
        _allPatients,
        doctorName: _doctorName,
        currentNextPatient: _currentHeroPatient,
        queuePatients: List.from(_queuePatients),
      ),
    );
  }

  void _buildPatientsList(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> patientDocs,
    List<QueryDocumentSnapshot<Map<String, dynamic>>> recordDocs,
    List<QueryDocumentSnapshot<Map<String, dynamic>>> appointmentDocs,
  ) {
    final prescriptionsMap = <String, List<Prescription>>{};
    final labsMap = <String, List<LabReport>>{};

    for (final doc in recordDocs) {
      final data = doc.data();
      final patientId = data['patientId']?.toString() ?? '';
      if (patientId.isEmpty) continue;

      final type = data['type']?.toString() ?? '';
      final title = data['title']?.toString() ?? '';
      final createdTs = data['createdAt'];
      final date =
          createdTs is Timestamp ? createdTs.toDate() : DateTime.now();

      if (type == 'prescription') {
        prescriptionsMap.putIfAbsent(patientId, () => []);
        prescriptionsMap[patientId]!.add(
          Prescription(id: doc.id, medicationName: title, date: date),
        );
      } else if (type == 'lab') {
        labsMap.putIfAbsent(patientId, () => []);
        labsMap[patientId]!.add(
          LabReport(id: doc.id, title: title, date: date),
        );
      }
    }

    final activeIds = appointmentDocs
        .where((d) => d.data()['status']?.toString() == 'in_consultation')
        .map((d) => d.data()['patientId']?.toString() ?? '')
        .toSet();

    _allPatients = patientDocs.map((doc) {
      final data = doc.data();
      final name = data['fullName']?.toString() ?? 'Patient';
      final blood = data['bloodGroup']?.toString().trim() ?? '';
      final prescriptions = prescriptionsMap[doc.id] ?? [];
      final labs = labsMap[doc.id] ?? [];

      return {
        'id': doc.id,
        'name': name,
        'age': _parseAge(data['dateOfBirth']?.toString() ?? ''),
        'bloodGroup': blood.isEmpty ? '--' : blood,
        'phoneNumber': data['phoneNumber']?.toString() ?? '',
        'prescriptions': prescriptions.length,
        'labs': labs.length,
        'prescriptionItems': prescriptions,
        'labItems': labs,
        'avatar': null,
        'initials': _getInitials(name),
        'isActive': activeIds.contains(doc.id),
      };
    }).toList();

    _allPatients.sort((a, b) {
      final aActive = a['isActive'] == true ? 0 : 1;
      final bActive = b['isActive'] == true ? 0 : 1;
      if (aActive != bActive) return aActive.compareTo(bActive);
      return a['name'].toString().compareTo(b['name'].toString());
    });
  }

  void _updateActiveStatuses(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> appointmentDocs,
  ) {
    final activeIds = appointmentDocs
        .where((d) => d.data()['status']?.toString() == 'in_consultation')
        .map((d) => d.data()['patientId']?.toString() ?? '')
        .toSet();

    for (final patient in _allPatients) {
      patient['isActive'] = activeIds.contains(patient['id'].toString());
    }

    _allPatients.sort((a, b) {
      final aActive = a['isActive'] == true ? 0 : 1;
      final bActive = b['isActive'] == true ? 0 : 1;
      if (aActive != bActive) return aActive.compareTo(bActive);
      return a['name'].toString().compareTo(b['name'].toString());
    });
  }

  List<Map<String, dynamic>> _filterPatients(String query) {
    final search = query.trim().toLowerCase();
    if (search.isEmpty) {
      return List.from(_allPatients);
    }

    return _allPatients.where((patient) {
      final name = patient['name'].toString().toLowerCase();
      final bloodGroup = patient['bloodGroup'].toString().toLowerCase();
      final phone = patient['phoneNumber'].toString().toLowerCase();
      final id = patient['id'].toString().toLowerCase();
      return name.contains(search) ||
          bloodGroup.contains(search) ||
          phone.contains(search) ||
          id.contains(search);
    }).toList();
  }

  String _todayKey() {
    final now = DateTime.now();
    final month = now.month.toString().padLeft(2, '0');
    final day = now.day.toString().padLeft(2, '0');
    return '${now.year}-$month-$day';
  }

  String _parseAge(String dateOfBirth) {
    final match = RegExp(r'\d+').firstMatch(dateOfBirth);
    if (match != null) {
      return match.group(0) ?? '--';
    }
    return '--';
  }

  String _getInitials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  @override
  Future<void> close() {
    _queueSubscription?.cancel();
    _appointmentsSubscription?.cancel();
    return super.close();
  }
}
