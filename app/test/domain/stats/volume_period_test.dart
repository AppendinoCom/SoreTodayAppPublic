import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/stats/volume_period.dart';

void main() {
  // Wednesday.
  final now = DateTime(2026, 3, 11, 18);

  test('this and last week follow the week start', () {
    final monday = volumePeriodOf(VolumeRange.thisWeek, now: now);
    expect(monday.from, DateTime(2026, 3, 9));
    expect(monday.to, DateTime(2026, 3, 16));
    expect(monday.weeks, 1);
    final sunday = volumePeriodOf(
      VolumeRange.lastWeek,
      now: now,
      firstWeekday: DateTime.sunday,
    );
    expect(sunday.from, DateTime(2026, 3, 1));
    expect(sunday.to, DateTime(2026, 3, 8));
  });

  test('four weeks end with the running one', () {
    final period = volumePeriodOf(VolumeRange.fourWeeks, now: now);
    expect(period.from, DateTime(2026, 2, 16));
    expect(period.to, DateTime(2026, 3, 16));
    expect(period.weeks, 4);
    expect(period.before.from, DateTime(2026, 1, 19));
    expect(period.before.to, DateTime(2026, 2, 16));
  });

  test('a custom range takes its days whole and compares with as many '
      'days before', () {
    final custom = VolumePeriod.days(
      DateTime(2026, 3, 1),
      DateTime(2026, 3, 3),
    );
    expect(custom.days, 3);
    expect(custom.weeks, 1);
    expect(custom.lastDay, DateTime(2026, 3, 3));
    expect(
      custom.before,
      VolumePeriod.days(DateTime(2026, 2, 26), DateTime(2026, 2, 28)),
    );
    final long = VolumePeriod.days(DateTime(2026, 1, 1), DateTime(2026, 1, 14));
    expect(long.weeks, 2);
    expect(
      volumePeriodOf(VolumeRange.custom, now: now, custom: custom),
      custom,
    );
    // Without a range picked yet, the custom range is the four weeks.
    expect(
      volumePeriodOf(VolumeRange.custom, now: now),
      volumePeriodOf(VolumeRange.fourWeeks, now: now),
    );
  });

  test('a period across a clock change and New Year still counts whole '
      'days', () {
    final spring = VolumePeriod.days(
      DateTime(2026, 3, 23),
      DateTime(2026, 4, 5),
    );
    expect(spring.days, 14);
    final newYear = volumePeriodOf(
      VolumeRange.thisWeek,
      now: DateTime(2027, 1, 1),
    );
    expect(newYear.from, DateTime(2026, 12, 28));
    expect(newYear.to, DateTime(2027, 1, 4));
  });
}
