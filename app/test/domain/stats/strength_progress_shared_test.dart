import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/body_weight/body_weight.dart';
import 'package:soretoday/domain/body_weight/weight_rate.dart';
import 'package:soretoday/domain/model/week_kind.dart';
import 'package:soretoday/domain/profile/training_profile.dart';
import 'package:soretoday/domain/run/week_kinds.dart';
import 'package:soretoday/domain/stats/muscle_progress.dart';
import 'package:soretoday/domain/stats/progress_summary.dart';
import 'package:soretoday/domain/stats/strength_trend.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';

import '../cardio/shared_cases.dart';
import 'progress_cases.dart';

/// The cases the API's progress test reads too
/// (`fixtures/strength-progress.json`): the app is the reference.
void main() {
  final shared = sharedFile('strength-progress');
  final exercises = exercisesOf(shared);
  final now = DateTime.parse(shared['now']! as String);

  for (final json in casesOf(shared, 'cases')) {
    test(json['name']! as String, () {
      final expected = json['expected']! as Json;
      final workouts = workoutsOf(json);
      final window = ProgressWindow(now: now);
      final kinds = WeekKinds({
        'p': [
          for (final kind in json['weeks']! as List<Object?>)
            WeekKind.values.byName(kind! as String),
        ],
      });
      final sets = WindowSets.of(workouts, window, weekKinds: kinds);
      final lifts = keyLifts([
        for (final id in sets.exerciseIds) ?exerciseTrendOf(id, sets),
      ]);
      final muscles = muscleProgressOf(
        workouts,
        exercises,
        window,
        weekKinds: kinds,
      );

      expect([for (final lift in lifts) _lift(lift)], expected['keyLifts']);
      expect([for (final m in muscles) _muscle(m)], expected['muscles']);
      final verdicts = expected['verdicts']! as Json;
      for (final MapEntry(key: goal, :value) in verdicts.entries) {
        final summary = progressSummary(
          goal: TrainingGoal.values.byName(goal),
          workouts: workouts,
          now: now,
          muscles: muscles,
          lifts: lifts,
          weightRate: _rate(json['weightPerWeek'] as num?),
        );
        expect(
          {'verdict': summary.verdict.name, 'change': summary.change},
          value,
          reason: goal,
        );
      }
    });
  }
}

Json _lift(ExerciseTrend lift) => {
  'exerciseId': lift.exerciseId,
  'change': lift.change,
  'direction': lift.direction.name,
  'sessions': lift.sessions,
  'countsRir': lift.countsRir,
};

Json _muscle(MuscleProgress muscle) => {
  'muscle': muscle.muscle,
  'status': muscle.status.name,
  'change': muscle.change,
  'reason': muscle.noTrendReason?.name,
  'lifts': [for (final lift in muscle.lifts) lift.exerciseId],
  'earlierSetsPerWeek': muscle.earlierSetsPerWeek,
  'recentSetsPerWeek': muscle.recentSetsPerWeek,
};

WeightRate? _rate(num? perWeek) => perWeek == null
    ? null
    : WeightRate(
        kilogramsPerWeek: perWeek.toDouble(),
        latest: WeighIn(id: 'w', day: CalendarDay(2026, 4, 26), kilograms: 80),
        weighIns: 5,
        days: 20,
      );
