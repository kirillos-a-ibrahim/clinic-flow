import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'record_state.dart';

class RecordsCubit extends Cubit<RecordsState> {
  RecordsCubit() : super(RecordsState(selectedCategory: 0, records: [])) {
    loadRecords();
  }

  final db = FirebaseFirestore.instance;
  String get u_id => FirebaseAuth.instance.currentUser?.uid ?? '';

  // التاريخ
  String format_Date(DateTime d) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[d.month - 1]} ${d.day.toString().padLeft(2, '0')}, ${d.year}';
  }

  // تحويل مستندات Firestore إلى RecordItem مع تاريخها للترتيب
    List<MapEntry<DateTime, RecordItem>> _toItems(
    QuerySnapshot<Map<String, dynamic>> snap,
    bool isPrescription,
  ) {
    final result = <MapEntry<DateTime, RecordItem>>[];

    for (final doc in snap.docs) {
      final data = doc.data();
      final date =
          ((data['createdAt'] ?? data['updatedAt']) as Timestamp?)?.toDate() ??
          DateTime.now();

      // الروشتة: كل عنصر في items يتعرض لوحده
      if (isPrescription) {
        final items = List<String>.from(data['items'] ?? []);
        for (final name in items) {
          result.add(
            MapEntry(
              date,
              RecordItem(
                title: name,
                date: format_Date(date),
                isPrescription: true,
              ),
            ),
          );
        }
      } else {
        result.add(
          MapEntry(
            date,
            RecordItem(
              title: data['title'] ?? 'Lab',
              date: format_Date(date),
              isPrescription: false,
            ),
          ),
        );
      }
    }

    return result;
  }
  // تحميل الروشتات واللابز من Firestore
  Future<void> loadRecords() async {
    final prescSnap = await db
        .collection('prescriptions')
        .where('patientId', isEqualTo: u_id)
        .get();
    final labsSnap = await db
        .collection('labs')
        .where('patientId', isEqualTo: u_id)
        .get();

    final all = [..._toItems(prescSnap, true), ..._toItems(labsSnap, false)];
    all.sort((a, b) => b.key.compareTo(a.key)); // الأحدث الأول

    if (isClosed) return;
    emit(state.copyWith(records: all.map((e) => e.value).toList()));
  }

  void changeCategory(int index) {
    emit(state.copyWith(selectedCategory: index));
  }

  Future<void> uploadRecord(RecordItem item) async {
    await db.collection('labs').add({
      'patientId': u_id,
      'title': item.title,
      'createdAt': FieldValue.serverTimestamp(),
    });

    List<RecordItem> newRecords = [item, ...state.records];

    emit(state.copyWith(records: newRecords, selectedCategory: 0));
  }
}
