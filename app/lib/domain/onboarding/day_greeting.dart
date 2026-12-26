/// The part of the day a greeting goes by.
enum DayPart { morning, afternoon, evening }

/// Morning until noon, afternoon until six, evening after, in the local
/// time of [now].
DayPart dayPartOf(DateTime now) {
  final hour = now.toLocal().hour;
  if (hour >= 4 && hour < 12) return DayPart.morning;
  if (hour >= 12 && hour < 18) return DayPart.afternoon;
  return DayPart.evening;
}

/// Whether [finishedAt] falls on the local calendar day of [now].
bool isSameDay(DateTime? finishedAt, DateTime now) {
  final at = finishedAt?.toLocal();
  if (at == null) return false;
  final today = now.toLocal();
  return at.year == today.year &&
      at.month == today.month &&
      at.day == today.day;
}
