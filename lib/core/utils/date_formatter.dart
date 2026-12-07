class DateFormatter {
  static const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const _months = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];

  static String weekdayShort(DateTime d) => _weekdays[d.weekday - 1];
  static String monthShort(DateTime d) => _months[d.month - 1].substring(0, 3);
  static String monthYear(DateTime d) => '${_months[d.month - 1]} ${d.year}';
  static String day2(DateTime d) => d.day.toString().padLeft(2, '0');
  static String date(DateTime d) => '${monthShort(d)} ${day2(d)}, ${d.year}';

  static String time(DateTime d) {
    final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final m = d.minute.toString().padLeft(2, '0');
    final p = d.hour >= 12 ? 'PM' : 'AM';
    return '${h.toString().padLeft(2, '0')}:$m $p';
  }

  static String summary(DateTime d) =>
      '${weekdayShort(d)}, ${monthShort(d)} ${d.day} · ${time(d)}';

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;


  static const _weekdaysFull = [
    'Monday', 'Tuesday', 'Wednesday', 'Thursday',
    'Friday', 'Saturday', 'Sunday',
  ];

  static String weekdayFull(DateTime d) => _weekdaysFull[d.weekday - 1];

  static String fullDate(DateTime d) =>
      '${weekdayFull(d)}, ${monthShort(d)} ${d.day}, ${d.year}';

  static String timeNoPad(DateTime d) {
    final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final m = d.minute.toString().padLeft(2, '0');
    final p = d.hour >= 12 ? 'PM' : 'AM';
    return '$h:$m $p';
  }

  static String timeAgo(DateTime d) {
    final diff = DateTime.now().difference(d);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  static String dayLabel(DateTime d) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(d.year, d.month, d.day);
    final diff = target.difference(today).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Tomorrow';
    return '${weekdayShort(d)}, ${monthShort(d)} ${d.day}';
  }
}