import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/wellness/load_points.dart';
import 'package:soretoday/domain/wellness/training_load.dart';

// The worked examples of docs/WELLNESS.md §4.4, training load half.

final _today = CalendarDay(2026, 12, 15);

/// [weeks] blocks of 7 days ending today, oldest first; each block's
/// points spread over three training days.
Map<CalendarDay, DayLoad> _weeks(List<double> weeks) {
  final loads = <CalendarDay, DayLoad>{};
  for (final (index, week) in weeks.indexed) {
    final block = weeks.length - 1 - index;
    if (week == 0) continue;
    for (final day in [0, 2, 4]) {
      loads[_today.addDays(-block * 7 - day)] = DayLoad(
        lifting: week * 2 / 3 / 3,
        cardio: week / 3 / 3,
      );
    }
  }
  return loads;
}

final _sixWeeksAgo = _today.addDays(-41);

void main() {
  test('steady: six weeks of 198 → ratio 1.00, Steady', () {
    final load = trainingLoadOf(
      _weeks(List.filled(6, 198)),
      _today,
      logStart: _sixWeeksAgo,
    );
    expect(load.week.total, closeTo(198, 1e-9));
    expect(load.usual, closeTo(198, 1e-9));
    expect(load.ratio, closeTo(1, 1e-9));
    expect(load.status, LoadStatus.steady);
  });

  test('a bigger week: five of 198, this one 257 → usual 207.8, ×1.24, '
      'Building', () {
    final load = trainingLoadOf(
      _weeks([...List.filled(5, 198.0), 257]),
      _today,
      logStart: _sixWeeksAgo,
    );
    expect(load.usual, closeTo(207.8, 0.05));
    expect(load.ratio, closeTo(1.24, 0.005));
    expect(load.status, LoadStatus.building);
  });

  test('a very big week: five of 198, this one 430 → usual 236.7, ×1.82, '
      'Overreaching', () {
    final load = trainingLoadOf(
      _weeks([...List.filled(5, 198.0), 430]),
      _today,
      logStart: _sixWeeksAgo,
    );
    expect(load.usual, closeTo(236.7, 0.05));
    expect(load.ratio, closeTo(1.82, 0.005));
    expect(load.status, LoadStatus.overreaching);
  });

  test('a week off: five of 198, this one 0 → usual 165, ratio 0, '
      'Below usual', () {
    final load = trainingLoadOf(
      _weeks([...List.filled(5, 198.0), 0]),
      _today,
      logStart: _sixWeeksAgo,
    );
    expect(load.usual, closeTo(165, 1e-9));
    expect(load.ratio, 0);
    expect(load.status, LoadStatus.below);
  });

  test('a new lifter: 3 weeks of log → Calibrating, the usual week from the '
      'days there are', () {
    final load = trainingLoadOf(
      _weeks(List.filled(3, 198)),
      _today,
      logStart: _today.addDays(-20),
    );
    expect(load.status, LoadStatus.calibrating);
    expect(load.usual, closeTo(198, 1e-9));
  });

  test('fewer than 8 training days in the 42 → Calibrating', () {
    final loads = {
      for (var back = 0; back < 7; back++)
        _today.addDays(-back * 6): const DayLoad(lifting: 60),
    };
    final load = trainingLoadOf(loads, _today, logStart: _sixWeeksAgo);
    expect(load.status, LoadStatus.calibrating);
  });

  test('no log at all → Calibrating with no ratio', () {
    final load = trainingLoadOf(const {}, _today, logStart: null);
    expect(load.status, LoadStatus.calibrating);
    expect(load.ratio, isNull);
  });

  test('each band includes its lower end', () {
    expect(loadStatusOf(0.79), LoadStatus.below);
    expect(loadStatusOf(0.8), LoadStatus.steady);
    expect(loadStatusOf(1.1), LoadStatus.building);
    expect(loadStatusOf(1.3), LoadStatus.pushing);
    expect(loadStatusOf(1.5), LoadStatus.overreaching);
  });

  test('the 6-week chart: blocks of 7 days ending today, oldest first, '
      'lifting and cardio apart', () {
    final blocks = weeklyLoadsOf(_weeks([100, 0, 200, 0, 0, 300]), _today);
    expect(blocks.map((b) => b.total.round()), [100, 0, 200, 0, 0, 300]);
    expect(blocks.last.lifting, closeTo(200, 1e-9));
    expect(blocks.last.cardio, closeTo(100, 1e-9));
  });
}
