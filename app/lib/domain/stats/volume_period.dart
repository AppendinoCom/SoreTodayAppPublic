import 'periods.dart';

/// The spans the muscle volume can be looked at over.
enum VolumeRange { thisWeek, lastWeek, fourWeeks, custom }

/// A span of whole days, `[from, to)`, local midnights.
class VolumePeriod {
  VolumePeriod(DateTime from, DateTime to)
    : from = dayOf(from),
      to = dayOf(to),
      days = daysBetween(dayOf(from), dayOf(to));

  /// The days from [first] to [last], both included.
  factory VolumePeriod.days(DateTime first, DateTime last) {
    final end = dayOf(last);
    return VolumePeriod(first, DateTime(end.year, end.month, end.day + 1));
  }

  final DateTime from;
  final DateTime to;

  /// Calendar days in it.
  final int days;

  /// Weeks the per-week figures divide by: one for a week or less.
  double get weeks => days <= 7 ? 1 : days / 7;

  /// The last day in it.
  DateTime get lastDay => DateTime(to.year, to.month, to.day - 1);

  /// As many days right before it, to compare with.
  VolumePeriod get before =>
      VolumePeriod(DateTime(from.year, from.month, from.day - days), from);

  @override
  bool operator ==(Object other) =>
      other is VolumePeriod && other.from == from && other.to == to;

  @override
  int get hashCode => Object.hash(from, to);
}

/// The period [range] stands for at [now]; [custom] is what a
/// [VolumeRange.custom] range is, and its default the four weeks.
VolumePeriod volumePeriodOf(
  VolumeRange range, {
  required DateTime now,
  int firstWeekday = DateTime.monday,
  VolumePeriod? custom,
}) {
  final week = weekStartOf(now, firstWeekday: firstWeekday);
  return switch (range) {
    VolumeRange.thisWeek => VolumePeriod(week, addWeeks(week, 1)),
    VolumeRange.lastWeek => VolumePeriod(addWeeks(week, -1), week),
    VolumeRange.fourWeeks => VolumePeriod(
      addWeeks(week, -3),
      addWeeks(week, 1),
    ),
    VolumeRange.custom =>
      custom ??
          volumePeriodOf(
            VolumeRange.fourWeeks,
            now: now,
            firstWeekday: firstWeekday,
          ),
  };
}
