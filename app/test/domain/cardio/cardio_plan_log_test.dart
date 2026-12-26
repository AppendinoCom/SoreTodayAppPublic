import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_catalogue.dart';
import 'package:soretoday/domain/cardio/cardio_log.dart';
import 'package:soretoday/domain/cardio/cardio_metrics.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/cardio/cardio_paces.dart';
import 'package:soretoday/domain/cardio/cardio_plan.dart';
import 'package:soretoday/domain/cardio/cardio_session.dart';
import 'package:soretoday/domain/cardio/session_builder.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';

final _at = DateTime(2026, 12, 7, 18);

void main() {
  final session = buildSession(
    CardioSessionType.intervals,
    CardioModality.outdoorRun,
    minutes: 40,
    paces: const CardioPaces(300, isOwn: true),
    focus: RunFocus.fiveK,
  );
  final exerciseId = cardioExerciseId(CardioModality.outdoorRun);
  final plan = cardioRoutine(
    session,
    id: 'r1',
    name: 'Intervals',
    exerciseId: exerciseId,
  );

  test('a session becomes a slot of one set per segment, in order', () {
    final slot = plan.slots.single;
    expect(slot.inputMode, SetInputMode.distance);
    expect(slot.sets, hasLength(session.segments.length));
    expect(slot.sets.first.type, SetType.warmup);
    expect(slot.sets.skip(1).every((s) => s.type == SetType.working), isTrue);
    expect(
      segmentsOf(slot.sets)!.map((s) => s.kind),
      session.segments.map((s) => s.kind),
    );
  });

  test('the plan survives JSON with its targets', () {
    final back = Routine.fromJson(plan.toJson());
    final segments = segmentsOf(back.slots.single.sets)!;
    expect(
      segments.map((s) => s.target),
      session.segments.map((s) => s.target),
    );
    expect(
      segments.map((s) => s.meters),
      session.segments.map((s) => s.meters),
    );
  });

  test('a plain cardio slot is no structured session', () {
    expect(segmentsOf(const [PlannedSet(seconds: 1800)]), isNull);
    expect(segmentsOf(const [PlannedSet(), PlannedSet()]), isNull);
  });

  test('metrics survive JSON and say nothing when empty', () {
    const metrics = CardioMetrics(
      incline: 2.5,
      level: 6,
      cadence: 172,
      heartRate: 151,
      calories: 410,
    );
    expect(CardioMetrics.fromJson(metrics.toJson()), metrics);
    expect(CardioMetrics.fromJson(<String, Object?>{}), isNull);
    expect(CardioMetrics.fromJson('x'), isNull);
    final set = LoggedSet(
      type: SetType.working,
      index: 0,
      loggedAt: _at,
      seconds: 60,
      cardio: metrics,
    );
    expect(LoggedSet.fromJson(set.toJson()).cardio, metrics);
  });

  group('cardioActivities', () {
    final run = Exercise(
      id: exerciseId,
      name: 'Run',
      libraryId: '0685',
      inputMode: SetInputMode.distance,
    );
    const bench = Exercise(id: 'bench', name: 'Bench Press');
    LoggedSet set(int index, int seconds, num? meters, {int? hr}) => LoggedSet(
      type: SetType.working,
      index: index,
      loggedAt: _at,
      seconds: seconds,
      meters: meters,
      cardio: hr == null ? null : CardioMetrics(heartRate: hr),
    );

    test('a planned interval run is hard, with its repeats as efforts', () {
      final workout = Workout(
        id: 'w1',
        startedAt: _at,
        completedAt: _at,
        plan: plan,
        exercises: [
          WorkoutExercise(
            exerciseId: exerciseId,
            slotId: plan.slots.single.id,
            sets: [
              set(0, 90, 400, hr: 170),
              set(1, 90, null, hr: 130),
              set(2, 88, 400, hr: 172),
            ],
          ),
          const WorkoutExercise(exerciseId: 'bench', sets: []),
        ],
      );
      final activities = cardioActivities(
        [workout],
        {exerciseId: run, 'bench': bench},
      );
      final a = activities.single;
      expect(a.isHard, isTrue);
      expect((a.seconds, a.meters), (268, 800));
      expect(a.efforts.map((e) => e.meters), [800, 400, 400]);
      expect(a.heartRate, 157);
      expect(a.modality, CardioModality.outdoorRun);
    });

    test('a freely logged run is easy; unknown exercises are skipped', () {
      final workout = Workout(
        id: 'w2',
        startedAt: _at,
        exercises: [
          WorkoutExercise(exerciseId: exerciseId, sets: [set(0, 1800, 5000)]),
          WorkoutExercise(exerciseId: 'gone', sets: [set(0, 60, 100)]),
        ],
      );
      final a = cardioActivities([workout], {exerciseId: run}).single;
      expect(a.isHard, isFalse);
      expect(a.pace, 360);
    });
  });
}
