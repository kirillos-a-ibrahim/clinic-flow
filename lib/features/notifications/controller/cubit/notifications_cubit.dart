import 'package:flutter_bloc/flutter_bloc.dart';
import 'notifications_state.dart';

class NotificationsCubit extends Cubit<NotificationsState> {
  NotificationsCubit()
      : super(NotificationsState(
    items: _dummyNotifications(),
    filter: NotificationFilter.all,
  ));

  static List<NotificationModel> _dummyNotifications() {
    final now = DateTime.now();
    final tomorrowSlot = DateTime(now.year, now.month, now.day + 1, 8, 30);
    return [
      NotificationModel(
        id: '1',
        type: NotificationType.liveQueue,
        tag: 'Live Queue Call',
        title: "It's Your Turn",
        createdAt: now,
        location: 'Suite 4B',
      ),
      NotificationModel(
        id: '2',
        type: NotificationType.waitlist,
        tag: 'Waitlist Opportunity',
        title: 'Earlier Slot Freed Up',
        createdAt: now.subtract(const Duration(minutes: 12)),
        slotTime: tomorrowSlot,
      ),
      NotificationModel(
        id: '3',
        type: NotificationType.reminder,
        tag: "Today's Schedule",
        title: '1-Hour Appointment Reminder',
        createdAt: now.subtract(const Duration(minutes: 45)),
        isRead: true,
      ),
      NotificationModel(
        id: '4',
        type: NotificationType.record,
        tag: 'Health Record',
        title: 'New Prescription Added',
        createdAt: now.subtract(const Duration(hours: 2)),
        isRead: true,
      ),
    ];
  }

  void selectFilter(NotificationFilter filter) {
    emit(state.copyWith(filter: filter));
  }

  void markAllRead() {
    emit(state.copyWith(
      items: state.items.map((n) => n.copyWith(isRead: true)).toList(),
    ));
  }

  void markRead(String id) {
    emit(state.copyWith(
      items: state.items
          .map((n) => n.id == id ? n.copyWith(isRead: true) : n)
          .toList(),
    ));
  }

  void claimSlot(String id) => _remove(id);

  void passSlot(String id) => _remove(id);

  void _remove(String id) {
    emit(state.copyWith(
      items: state.items.where((n) => n.id != id).toList(),
    ));
  }
}