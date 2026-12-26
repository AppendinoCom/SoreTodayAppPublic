import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_log.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/cardio/cardio_zone_stats.dart';

CardioActivity _run(DateTime at, List<int>? zones, {int? target}) =>
    CardioActivity(
      workoutId: 'w',
      exerciseId: 'run',
      at: at,
      modality: CardioModality.outdoorRun,
      seconds: 1800,
      meters: 5000,
      zoneSeconds: zones,
      targetZone: target,
    );

void main() {
  final now = DateTime(2026, 12, 9);

  test('zone weeks add up the zones of each week', () {
    final weeks = zoneWeeks(
      [
        _run(DateTime(2026, 12, 8), [0, 600, 60, 0, 0]),
        _run(DateTime(2026, 12, 9), [0, 300, 0, 0, 0]),
        _run(DateTime(2026, 12, 1), [10, 0, 0, 0, 0]),
        _run(DateTime(2026, 12, 9), null),
      ],
      now: now,
      weeks: 2,
    );
    expect(weeks.map((w) => w.seconds), [
      [10, 0, 0, 0, 0],
      [0, 900, 60, 0, 0],
    ]);
  });

  test('on target counts only sessions with a planned zone', () {
    expect(
      onTarget([
        _run(now, [0, 600, 0, 0, 0]),
      ]),
      isNull,
    );
    expect(
      onTarget([
        _run(now, [0, 900, 300, 0, 0], target: 2),
        _run(now, [0, 600, 0, 0, 0]),
      ]),
      0.75,
    );
  });
}
