import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_metrics.dart';
import 'package:soretoday/domain/library/muscles.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/wellness/load_points.dart';
import 'package:soretoday/domain/wellness/strain.dart';

import '../../support/workout_builders.dart';

// The worked examples of docs/WELLNESS.md §4.4, Strain half.

const _exercises = {
  'press': Exercise(
    id: 'press',
    name: 'Bench Press',
    primaryMuscles: [Muscle.chest],
  ),
  'run': Exercise(
    id: 'run',
    name: 'Run',
    primaryMuscles: [Muscle.cardio],
    inputMode: SetInputMode.distance,
  ),
};

final _day = DateTime(2026, 12, 15);

LoggedSet _zones(List<int> minutes) => LoggedSet(
  type: SetType.working,
  index: 0,
  loggedAt: _day,
  seconds: minutes.fold<int>(0, (sum, m) => sum + m) * 60,
  meters: 3000,
  cardio: CardioMetrics(zoneSeconds: [for (final m in minutes) m * 60]),
);

/// A day of [loads] points on each of the days [back] days before [day].
Map<CalendarDay, DayLoad> _days(CalendarDay day, Map<int, double> loads) => {
  for (final MapEntry(key: back, value: load) in loads.entries)
    day.addDays(-back): DayLoad(lifting: load),
};

void main() {
  test('lifting and a cool-down: 16 hard and 4 easy sets, 20 min in zone 2, '
      'scale 75 → 66 points, Strain 59', () {
    final workout = workoutOn(_day, {
      'press': [
        for (var i = 0; i < 16; i++) loggedSet(80, 8, rir: 2),
        for (var i = 0; i < 4; i++) loggedSet(60, 10, rir: 4),
        loggedSet(40, 10, type: SetType.warmup),
      ],
      'run': [
        _zones([0, 20, 0, 0, 0]),
      ],
    });
    final session = sessionLoadOf(workout, _exercises);
    expect(session.hardSets, 16);
    expect(session.easySets, 4);
    expect(session.lifting, 54);
    expect(session.cardioPoints, closeTo(12, 1e-9));
    expect(session.total, closeTo(66, 1e-9));
    expect(strainOf(session.total, 75).round(), 59);
  });

  test('a long run: 10 / 50 / 20 / 10 / 0 minutes in zones → 70 points, '
      'Strain 61', () {
    final workout = workoutOn(_day, {
      'run': [
        _zones([10, 50, 20, 10, 0]),
      ],
    });
    final session = sessionLoadOf(workout, _exercises);
    expect(session.total, closeTo(70, 1e-9));
    expect(strainOf(session.total, 75).round(), 61);
  });

  test('cardio without zones counts its minutes times its intensity', () {
    final workout = workoutOn(_day, {
      'run': [cardioSet(1800, null)],
    });
    final points = sessionLoadOf(workout, _exercises).cardio.single;
    expect(points.zoneMinutes, isNull);
    expect(points.minutes, 30);
    // Nothing says how hard: zone 3, one point a minute.
    expect(points.points, 30);
  });

  test('an exercise the catalogue does not know counts for nothing', () {
    final workout = workoutOn(_day, {
      'mystery': [loggedSet(10, 10)],
    });
    expect(sessionLoadOf(workout, _exercises).total, 0);
  });

  test('a day sums its workouts, lifting and cardio apart', () {
    final loads = dayLoadsOf([
      workoutOn(_day, {
        'press': [loggedSet(80, 8)],
      }, id: 'a'),
      workoutOn(_day, {
        'run': [
          _zones([0, 0, 10, 0, 0]),
        ],
      }, id: 'b'),
    ], _exercises);
    final day = loads[CalendarDay.of(_day)]!;
    expect(day.lifting, 3);
    expect(day.cardio, closeTo(10, 1e-9));
  });

  group('the personal scale', () {
    test('a usual day of 66 → scale 72.0; a day of 66 reads 60', () {
      final scale = strainScaleOf(List.filled(6, 66));
      expect(scale.scale, closeTo(72.05, 0.01));
      expect(strainOf(66, scale.scale).round(), 60);
    });

    test('a big day: usual 66, 110 points → 78', () {
      final scale = strainScaleOf(List.filled(8, 66)).scale;
      expect(strainOf(110, scale).round(), 78);
    });

    test('an advanced lifter: usual 130 → scale 141.9; 130 / 180 / 66 '
        'points → 60 / 72 / 37', () {
      final scale = strainScaleOf(List.filled(10, 130)).scale;
      expect(scale, closeTo(141.9, 0.05));
      expect(strainOf(130, scale).round(), 60);
      expect(strainOf(180, scale).round(), 72);
      expect(strainOf(66, scale).round(), 37);
    });

    test('a light trainer: usual 30 → scale held at 40; 30 points → 53', () {
      final scale = strainScaleOf(List.filled(6, 30)).scale;
      expect(scale, 40);
      expect(strainOf(30, scale).round(), 53);
    });

    test('a new lifter: 4 training days in 42 → scale 75', () {
      final scale = strainScaleOf([66, 0, 70, 0, 80, 90]);
      expect(scale.scale, 75);
      expect(scale.usualDay, isNull);
    });

    test('the usual day is the median, the mean of the two middle days '
        'for an even count', () {
      expect(strainScaleOf([10, 20, 30, 40, 50, 60]).usualDay, 35);
      expect(strainScaleOf([10, 20, 30, 40, 50, 60, 70]).usualDay, 40);
    });

    test('a rest day: nothing → Strain 0', () {
      expect(strainOf(0, 75), 0);
    });
  });

  group('the Strain of a day', () {
    final today = CalendarDay(2026, 12, 15);

    test('takes its scale from the 42 days that end on it', () {
      final loads = _days(today, {
        for (var back = 0; back < 12; back++) back * 3: 66.0,
      });
      final strain = dayStrainOf(loads, today);
      expect(strain.usualDay, 66);
      expect(strain.shown, 60);
    });

    test('is fixed once the day ends: later days do not move it', () {
      final yesterday = today.addDays(-1);
      final before = _days(yesterday, {
        for (var back = 0; back < 8; back++) back * 3: 66.0,
      });
      final after = {...before, today: const DayLoad(lifting: 300)};
      expect(
        dayStrainOf(after, yesterday).scale,
        dayStrainOf(before, yesterday).scale,
      );
    });

    test('the usual day reads 60 on its own scale', () {
      final loads = _days(today, {
        for (var back = 0; back < 8; back++) back * 3: 66.0,
      });
      expect(dayStrainOf(loads, today).usualDayReads, 60);
    });

    test('with the scale held at 40 the usual day of 30 reads 53', () {
      final loads = _days(today, {
        for (var back = 0; back < 8; back++) back * 3: 30.0,
      });
      final strain = dayStrainOf(loads, today);
      expect(strain.scale, 40);
      expect(strain.usualDayReads, 53);
    });

    test('with the scale held at 150 the usual day of 200 reads 74', () {
      final loads = _days(today, {
        for (var back = 0; back < 8; back++) back * 3: 200.0,
      });
      final strain = dayStrainOf(loads, today);
      expect(strain.scale, 150);
      expect(strain.usualDayReads, 74);
    });

    test('a new lifter has no usual day to read', () {
      expect(dayStrainOf(const {}, today).usualDayReads, isNull);
    });

    test('a day older than the window counts for nothing', () {
      final loads = _days(today, {
        for (var back = 0; back < 6; back++) 42 + back: 66.0,
      });
      expect(dayStrainOf(loads, today).scale, 75);
    });
  });
}
