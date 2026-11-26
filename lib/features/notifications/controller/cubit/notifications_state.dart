enum NotificationType { liveQueue, waitlist, reminder, record }

enum NotificationFilter { all, urgent, appointments, records }

class NotificationModel {
  final String id;
  final NotificationType type;
  final String tag;
  final String title;
  final DateTime createdAt;
  final DateTime? slotTime;
  final String? location;
  final bool isRead;

  const NotificationModel({
    required this.id,
    required this.type,
    required this.tag,
    required this.title,
    required this.createdAt,
    this.slotTime,
    this.location,
    this.isRead = false,
  });

  NotificationModel copyWith({bool? isRead}) {
    return NotificationModel(
      id: id,
      type: type,
      tag: tag,
      title: title,
      createdAt: createdAt,
      slotTime: slotTime,
      location: location,
      isRead: isRead ?? this.isRead,
    );
  }
}

class NotificationsState {
  final List<NotificationModel> items;
  final NotificationFilter filter;

  const NotificationsState({required this.items, required this.filter});

  static bool _matches(NotificationFilter f, NotificationType t) {
    switch (f) {
      case NotificationFilter.all:
        return true;
      case NotificationFilter.urgent:
        return t == NotificationType.liveQueue;
      case NotificationFilter.appointments:
        return t == NotificationType.waitlist ||
            t == NotificationType.reminder;
      case NotificationFilter.records:
        return t == NotificationType.record;
    }
  }

  List<NotificationModel> get filtered =>
      items.where((n) => _matches(filter, n.type)).toList();

  int countFor(NotificationFilter f) =>
      items.where((n) => _matches(f, n.type)).length;

  bool get hasUnread => items.any((n) => !n.isRead);

  NotificationsState copyWith({
    List<NotificationModel>? items,
    NotificationFilter? filter,
  }) {
    return NotificationsState(
      items: items ?? this.items,
      filter: filter ?? this.filter,
    );
  }
}