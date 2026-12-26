import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/cardio/cardio_stats.dart';

import 'cardio_fixtures.dart';

void main() {
  final history = [
    activity(15, meters: 5000, minutes: 30),
    activity(8, modality: CardioModality.treadmill, meters: 10000, minutes: 55),
    activity(6, modality: CardioModality.rowing, meters: 6000, minutes: 25),
    activity(2, meters: 5000, minutes: 25),
    activity(1, modality: CardioModality.walk, minutes: 40),
  ];

  test('weeks hold time and distance per modality, empty weeks too', () {
    final weeks = cardioWeeks(history, now: monday, weeks: 5);
    expect(weeks, hasLength(5));
    expect(weeks.first.seconds, 0);
    final last = weeks.last;
    expect(last.weekStart, DateTime(2026, 12, 7));
    expect(last.seconds, 0); // Monday evening, nothing yet
    final previous = weeks[3];
    expect(previous.byModality[CardioModality.outdoorRun]!.meters, 5000);
    expect(previous.byModality[CardioModality.rowing]!.seconds, 1500);
    expect(previous.meters, 11000);
  });

  test('totals by modality, most time first', () {
    final totals = totalsByModality(history);
    expect(totals.keys.first, CardioModality.outdoorRun);
    expect(totals[CardioModality.outdoorRun]!.sessions, 2);
  });

  test('the pace trend joins outdoor and treadmill runs', () {
    final trend = paceTrend(history, CardioModality.outdoorRun);
    expect(trend.map((p) => p.pace), [360, 330, 300]);
  });

  test('best efforts: fastest pace over at least the distance', () {
    final efforts = bestEfforts(history, CardioModality.outdoorRun);
    expect(efforts.map((e) => (e.meters, e.seconds)), [
      (1000, 300),
      (5000, 1500),
      (10000, 3300),
    ]);
    final rowing = bestEfforts(history, CardioModality.rowing);
    expect(rowing.map((e) => e.meters), [500, 2000, 5000]);
  });

  test('longest and farthest sessions', () {
    final longest = longestSessions(history);
    expect(longest.longest!.seconds, 3300);
    expect(longest.farthest!.meters, 10000);
    expect(longestSessions(const []).longest, isNull);
  });
}
