enum NotificationType { liveQueue, waitlist, reminder, record }

enum NotificationFilter { all, urgent, appointments, records }

class NotificationModel {
  final String id;
  final NotificationType type;
  final String tag;
  final String title;
  final DateTime createdAt;
  final DateTime? slotTime; // للـ waitlist بس
  final String? location; // للـ live queue بس (مثلاً Suite 4B)
  final bool isRead;

  final String doctorId;
  final String doctorName;
  final String? appointmentId; // الحجز المرتبط بالإشعار

  const NotificationModel({
    required this.id,
    required this.type,
    required this.tag,
    required this.title,
    required this.createdAt,
    this.slotTime,
    this.location,
    this.isRead = false,
    this.doctorId = '',
    this.doctorName = '',
    this.appointmentId,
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
      doctorId: doctorId,
      doctorName: doctorName,
      appointmentId: appointmentId,
    );
  }
}

class NotificationsState {
  final List<NotificationModel> items;
  final NotificationFilter filter;
  final bool isLoading;
  final String? errorMessage;

  const NotificationsState({
    required this.items,
    required this.filter,
    this.isLoading = false,
    this.errorMessage,
  });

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
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return NotificationsState(
      items: items ?? this.items,
      filter: filter ?? this.filter,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}