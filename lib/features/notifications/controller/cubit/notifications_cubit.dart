import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/firebase_collections.dart';
import '../../../../core/utils/date_formatter.dart';
import 'notifications_state.dart';

class NotificationsCubit extends Cubit<NotificationsState> {
  NotificationsCubit()
      : super(const NotificationsState(
    items: [],
    filter: NotificationFilter.all,
    isLoading: true,
  )) {
    _listen();
  }

  // نفس القيم اللي بتستخدمها Doctor Queue وBookingCubit.
  static const String _statusBooked = 'waiting';
  static const String _statusCancelled = 'cancelled';

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _sub;

  void _emitSafe(NotificationsState s) {
    if (!isClosed) emit(s);
  }

  // ---------- القراءة (لحظية) ----------

  void _listen() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _emitSafe(state.copyWith(
        isLoading: false,
        errorMessage: 'Please log in first.',
      ));
      return;
    }

    _loadPatientHeader(user.uid, user.displayName);

    _sub = _firestore
        .collection(FirebaseCollections.notifications)
        .where('patientId', isEqualTo: user.uid)
        .snapshots()
        .listen(
          (snap) {
        final items = snap.docs
            .map(_fromDoc)
            .whereType<NotificationModel>()
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        _emitSafe(state.copyWith(
          items: items,
          isLoading: false,
          clearError: true,
        ));
      },
      onError: (_) {
        _emitSafe(state.copyWith(
          isLoading: false,
          errorMessage: 'Could not load notifications, check your connection.',
        ));
      },
    );
  }

  Future<void> _loadPatientHeader(String uid, String? displayName) async {
    try {
      final doc = await _firestore
          .collection(FirebaseCollections.patients)
          .doc(uid)
          .get();
      final d = doc.data();
      final name = (d?['fullName'] ?? displayName ?? '').toString().trim();
      final photo = (d?['photoUrl'] ?? '').toString().trim();
      _emitSafe(state.copyWith(patientName: name, patientPhoto: photo));
    } catch (_) {}
  }

  NotificationModel? _fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data();
    if (d['actionTaken'] != null) return null; // اتعمل فيه Claim/Pass

    final type = _typeOf((d['type'] ?? '').toString());
    final created = d['createdAt'];
    final slot = d['slotTime'];

    return NotificationModel(
      id: doc.id,
      type: type,
      tag: _tagOf(type),
      title: (d['title'] ?? '').toString(),
      body: (d['body'] ?? '').toString(),
      createdAt: created is Timestamp ? created.toDate() : DateTime.now(),
      slotTime: slot is Timestamp ? slot.toDate() : null,
      // TODO: الغرفة مش موجودة في بيانات الدكتور، لو الإشعار فيه room بنستخدمه.
      location: type == NotificationType.liveQueue
          ? (d['room'] ?? 'Suite 4B').toString()
          : null,
      isRead: d['isRead'] == true,
      doctorId: (d['doctorId'] ?? '').toString(),
      doctorName: (d['doctorName'] ?? '').toString(),
      appointmentId: d['appointmentId']?.toString(),
    );
  }

  static NotificationType _typeOf(String raw) {
    switch (raw) {
      case 'queue_called':
        return NotificationType.liveQueue;
      case 'waitlist_opportunity':
        return NotificationType.waitlist;
      case 'prescription_added':
      case 'record_added':
        return NotificationType.record;
      default: // appointment_reminder وأي نوع جديد
        return NotificationType.reminder;
    }
  }

  static String _tagOf(NotificationType t) {
    switch (t) {
      case NotificationType.liveQueue:
        return 'Live Queue Call';
      case NotificationType.waitlist:
        return 'Waitlist Opportunity';
      case NotificationType.reminder:
        return "Today's Schedule";
      case NotificationType.record:
        return 'Health Record';
    }
  }

  static String _dateKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static String _ageLabel(String? dateOfBirth) {
    final m = RegExp(r'^(\d+)').firstMatch(dateOfBirth ?? '');
    return m == null ? '' : '${m.group(1)} yrs';
  }

  // ---------- الفلاتر ----------

  void selectFilter(NotificationFilter filter) {
    emit(state.copyWith(filter: filter));
  }

  // ---------- قراءة الإشعارات ----------

  Future<void> markRead(String id) async {
    final i = state.items.indexWhere((n) => n.id == id);
    if (i == -1 || state.items[i].isRead) return;
    try {
      await _firestore
          .collection(FirebaseCollections.notifications)
          .doc(id)
          .update({'isRead': true});
    } catch (_) {
      // مش مهم نبوّظ الشاشة لو التحديث فشل
    }
  }

  Future<void> markAllRead() async {
    final unread = state.items.where((n) => !n.isRead).toList();
    if (unread.isEmpty) return;
    try {
      final batch = _firestore.batch();
      for (final n in unread) {
        batch.update(
          _firestore.collection(FirebaseCollections.notifications).doc(n.id),
          {'isRead': true},
        );
      }
      await batch.commit();
    } catch (_) {}
  }

  // ---------- Waitlist: Claim / Pass ----------

  /// بيرجع null لو نجح، أو رسالة الخطأ.
  Future<String?> claimSlot(String id) async {
    final i = state.items.indexWhere((n) => n.id == id);
    if (i == -1) return 'This opportunity is no longer available.';
    final n = state.items[i];

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return 'Please log in first.';
    final slot = n.slotTime;
    if (slot == null || n.doctorId.isEmpty) {
      return 'This opportunity is no longer valid.';
    }

    try {
      final patientDoc = await _firestore
          .collection(FirebaseCollections.patients)
          .doc(user.uid)
          .get();
      final p = patientDoc.data() ?? {};

      final hhmm =
          '${slot.hour.toString().padLeft(2, '0')}${slot.minute.toString().padLeft(2, '0')}';
      final newId = '${n.doctorId}_${_dateKey(slot)}_$hhmm';
      final appointments =
      _firestore.collection(FirebaseCollections.appointments);
      final newRef = appointments.doc(newId);
      final notificationRef =
      _firestore.collection(FirebaseCollections.notifications).doc(id);
      final oldId = n.appointmentId;
      final oldRef =
      (oldId != null && oldId != newId) ? appointments.doc(oldId) : null;

      await _firestore.runTransaction((tx) async {
        // كل القراءات الأول، وبعدين الكتابة.
        final existing = await tx.get(newRef);
        final old = oldRef == null ? null : await tx.get(oldRef);

        if (existing.exists && existing.data()?['status'] != _statusCancelled) {
          throw const _SlotTakenException();
        }

        // بنلغي حجزك القديم بس لو فعلًا بتاعك.
        if (old != null &&
            old.exists &&
            old.data()?['patientId'] == user.uid) {
          tx.update(oldRef!, {'status': _statusCancelled});
        }

        tx.set(newRef, {
          'appointmentTime': Timestamp.fromDate(slot),
          'createdAt': FieldValue.serverTimestamp(),
          'dateKey': _dateKey(slot),
          'doctorId': n.doctorId,
          'doctorName': n.doctorName,
          'patientAge': _ageLabel(p['dateOfBirth'] as String?),
          'patientBloodGroup': (p['bloodGroup'] ?? '').toString(),
          'patientId': user.uid,
          'patientName': (p['fullName'] ?? user.displayName ?? '').toString(),
          'reason': 'General Consultation',
          'status': _statusBooked,
          'timeSlot': DateFormatter.time(slot),
        });

        tx.update(notificationRef, {'isRead': true, 'actionTaken': 'claimed'});
      });
      return null;
    } on _SlotTakenException {
      await _setAction(id, 'expired');
      return 'Sorry, this slot was just taken.';
    } catch (_) {
      return 'Could not claim the slot, please try again.';
    }
  }

  Future<String?> passSlot(String id) async {
    try {
      await _setAction(id, 'passed');
      return null;
    } catch (_) {
      return 'Could not update the notification, please try again.';
    }
  }

  Future<void> _setAction(String id, String action) {
    return _firestore
        .collection(FirebaseCollections.notifications)
        .doc(id)
        .update({'isRead': true, 'actionTaken': action});
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}

class _SlotTakenException implements Exception {
  const _SlotTakenException();
}