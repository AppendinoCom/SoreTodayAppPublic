import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/cardio/cardio_plan.dart';
import 'package:soretoday/domain/cardio/cardio_segment.dart';
import 'package:soretoday/domain/cardio/cardio_session.dart';
import 'package:soretoday/domain/cardio/free_session.dart';
import 'package:soretoday/domain/cardio/session_goal.dart';
import 'package:soretoday/domain/cardio/heart_zones.dart';
import 'package:soretoday/domain/gym/gym_loads.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/workout_sheet.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/settings/weight_unit.dart';
import 'package:soretoday/domain/tips/tip.dart';
import 'package:soretoday/domain/tips/weight_grid.dart';
import 'package:soretoday/domain/watch/watch_view.dart';
import 'package:soretoday/domain/watch/watch_view_builder.dart';

import 'watch_fixtures.dart';

const _press = 'd1.press/press';

WatchWorkout _build({
  List<LoggedSet> logged = const [],
  Map<String, SlotTips> tips = const {},
  Map<String, WeightGrid> grids = const {},
  WeightUnit unit = WeightUnit.kg,
}) => buildWatchWorkout(
  workout: Workout(id: 'w1', startedAt: watchStart),
  name: 'Push A',
  weekNumber: 3,
  sheets: watchSheets(logged: logged),
  exerciseNames: const {'press': 'Incline DB Press', 'curl': 'Curl'},
  tips: tips,
  grids: grids,
  unit: unit,
);

void main() {
  test('the watch learns of pauses: those ended and the one going on', () {
    WatchWorkout build(Workout workout) => buildWatchWorkout(
      workout: workout,
      name: 'Push A',
      sheets: watchSheets(),
      exerciseNames: const {},
      unit: WeightUnit.kg,
    );
    final pausedAt = watchStart.add(const Duration(minutes: 20));
    final paused = build(
      Workout(
        id: 'w1',
        startedAt: watchStart,
        pausedSeconds: 90,
        pausedAt: pausedAt,
      ),
    ).toJson();
    expect(paused['pausedSeconds'], 90);
    expect(paused['pausedAt'], pausedAt.toUtc().toIso8601String());

    final plain = build(Workout(id: 'w1', startedAt: watchStart)).toJson();
    expect(plain.containsKey('pausedSeconds'), isFalse);
    expect(plain.containsKey('pausedAt'), isFalse);

    final kept = build(
      Workout(id: 'w1', startedAt: watchStart, pausedSeconds: 90),
    ).withRest(watchStart);
    expect(kept.pausedSeconds, 90);
  });

  test('an exercise completed early is marked and the watch moves on', () {
    final workout = buildWatchWorkout(
      workout: Workout(id: 'w1', startedAt: watchStart),
      name: 'Push A',
      sheets: watchSheets(
        logged: [loggedSet(SetType.working, 0, weight: 30, reps: 8)],
        pressCompletedAt: watchStart,
      ),
      exerciseNames: const {},
      unit: WeightUnit.kg,
    );
    final press = workout.exercises.first;
    expect(press.isCompleted, isTrue);
    expect(press.toJson()['completed'], isTrue);
    expect(workout.exercises.last.toJson().containsKey('completed'), isFalse);
    expect(workout.current?.exerciseKey, 'd1.curl/curl');
  });

  test('without tips Done logs last time, reps kept in the plan range', () {
    final press = _build().exercises.first;
    expect(press.name, 'Incline DB Press');
    final working = press.sets.where((s) => s.type == SetType.working);
    // Last time 30 × 9 and 30 × 7 against a plan of 6-8.
    expect([for (final s in working) s.suggested.weight], [30, 30]);
    expect([for (final s in working) s.suggested.reps], [8, 7]);
    expect([for (final s in working) s.last?.reps], [9, 7]);
    expect(working.first.repsMin, 6);
    expect(working.first.repsMax, 8);
  });

  test('a weight tip wins over last time', () {
    final tips = SlotTips(
      sets: [
        null,
        const SetTip(
          type: SetType.working,
          index: 0,
          reason: TipReason.historyIncrease,
          weight: 32.5,
        ),
      ],
    );
    final press = _build(tips: {_press: tips}).exercises.first;
    final first = press.sets.firstWhere((s) => s.type == SetType.working);
    expect(first.suggested.weight, 32.5);
    expect(first.last?.weight, 30);
  });

  test('RIR only where the plan sets it, never on a warm-up', () {
    final press = _build().exercises.first;
    expect([for (final s in press.sets) s.rir], [null, null, 2]);
    expect(press.sets.first.type, SetType.warmup);
  });

  test('the set after a rest travels with what the phone suggests for it', () {
    // The watch's rest screen shows the next set from these values (W5).
    final tips = SlotTips(
      sets: [
        null,
        const SetTip(
          type: SetType.working,
          index: 0,
          reason: TipReason.historyIncrease,
          weight: 32.5,
        ),
      ],
    );
    final view = _build(
      logged: [loggedSet(SetType.warmup, 0, weight: 15, reps: 8)],
      tips: {_press: tips},
    );
    expect((view.current?.type, view.current?.index), (SetType.working, 0));
    final json = view.toJson();
    final press = (json['exercises']! as List).first as Map<String, Object?>;
    final sets = (press['sets']! as List).cast<Map<String, Object?>>();
    expect(sets[1]['suggested'], {'weight': 32.5, 'reps': 8});
    expect(sets[1].containsKey('rir'), isFalse);
    expect(sets[2]['suggested'], {'weight': 30, 'reps': 7});
    expect(sets[2]['rir'], 2);
    expect(sets[0].containsKey('rir'), isFalse, reason: 'never on a warm-up');
  });

  test('rest follows the plan; a warm-up rests its own time', () {
    final press = _build().exercises.first;
    expect([for (final s in press.sets) s.restSeconds], [30, 120, 120]);
  });

  test('the current set is the phone’s next one', () {
    final view = _build(
      logged: [
        loggedSet(SetType.warmup, 0, weight: 15, reps: 8),
        loggedSet(SetType.working, 0, weight: 30, reps: 8),
      ],
    );
    expect(view.current?.exerciseKey, _press);
    expect((view.current?.type, view.current?.index), (SetType.working, 1));
    expect(view.exercises.first.sets[1].logged?.weight, 30);
  });

  test('the Crown steps through the gym’s dumbbells around the target', () {
    final press = _build(
      grids: {
        _press: WeightGrid(
          WeightUnit.kg,
          steps: ListedWeights([10, 20, 30, 32.5, 35, 40]),
        ),
      },
    ).exercises.first;
    expect(press.crownWeights, [10, 20, 30, 32.5, 35, 40]);
  });

  test('without a gym the Crown steps by the unit’s usual step', () {
    final kg = _build().exercises.first.crownWeights;
    expect(kg.contains(27.5) && kg.contains(32.5), isTrue);
    final lb = _build(unit: WeightUnit.lb).exercises.first.crownWeights;
    // 30 kg is 66.1 lb, on the 5 lb grid 65 lb.
    expect(lb.any((w) => (WeightUnit.lb.fromKg(w) - 70).abs() < 0.05), isTrue);
  });

  test('the whole state encodes for the watch', () {
    final json = WatchState(
      sentAt: watchStart,
      workout: _build(),
      today: const WatchToday(name: 'Push A', exerciseCount: 2, weekNumber: 3),
    ).toJson();
    expect(json['type'], 'state');
    final workout = json['workout']! as Map<String, Object?>;
    expect(workout['unit'], 'kg');
    expect(workout['perKg'], 1.0);
    final exercises = workout['exercises']! as List<Object?>;
    expect(exercises, hasLength(2));
    expect((json['today']! as Map)['week'], 3);
  });

  test('a superset, a note and a load list travel with the exercise', () {
    final sheet = watchSheets().first;
    final listed = buildWorkoutSheets(
      plan: Routine(
        id: 'd1',
        name: 'Push A',
        slots: [
          Slot(
            id: 'd1.band',
            exerciseId: 'band',
            sets: const [
              PlannedSet(),
              PlannedSet(type: SetType.hold),
            ],
            inputMode: SetInputMode.choice,
            supersetGroup: 'A',
            note: 'Slow on the way down',
            choices: const ChoiceScale(
              values: [
                ChoiceValue('Green', color: '#00AA00'),
                ChoiceValue('Blue'),
              ],
            ),
          ),
        ],
      ),
      workout: Workout(id: 'w1', startedAt: watchStart),
      previous: const {},
    );
    final workout = buildWatchWorkout(
      workout: Workout(id: 'w1', startedAt: watchStart),
      name: 'Push A',
      sheets: [sheet, ...listed],
      exerciseNames: const {},
      notes: {listed.single.key: 'Slow on the way down'},
      unit: WeightUnit.kg,
    );
    final band = workout.exercises.last;
    expect(band.supersetGroup, 'A');
    expect(band.note, 'Slow on the way down');
    expect(band.choices.map((c) => c.label), ['Green', 'Blue']);
    expect(band.choices.first.color, '#00AA00');
    expect(band.sets.map((s) => s.kind), [
      WatchSetKind.choice,
      WatchSetKind.time,
    ]);
    expect(band.toJson()['superset'], 'A');
    expect(workout.exercises.first.toJson().containsKey('choices'), isFalse);
  });

  test('a cardio session travels with its activity, segments and zones', () {
    final session = buildWorkoutSheets(
      plan: Routine(
        id: 'd1',
        name: 'Run',
        slots: [
          cardioSlot(
            const CardioSession(
              type: CardioSessionType.intervals,
              modality: CardioModality.outdoorRun,
              segments: [
                CardioSegment(
                  seconds: 300,
                  target: CardioTarget(kind: SegmentKind.warmup, effort: 3),
                ),
                CardioSegment(
                  seconds: 180,
                  target: CardioTarget(
                    kind: SegmentKind.work,
                    effort: 8,
                    paceFrom: 300,
                    paceTo: 320,
                  ),
                ),
              ],
            ),
            id: 'd1.run',
            exerciseId: 'run',
          ),
        ],
      ),
      workout: Workout(id: 'w1', startedAt: watchStart),
      previous: const {},
    );
    final workout = buildWatchWorkout(
      workout: Workout(id: 'w1', startedAt: watchStart),
      name: 'Run',
      sheets: session,
      exerciseNames: const {},
      modalities: {session.single.key: CardioModality.outdoorRun},
      zones: HeartZones.fromReserve(resting: 55, max: 185),
      unit: WeightUnit.kg,
    );
    final run = workout.exercises.single;
    expect(run.cardio?.activity, 'running');
    expect(run.cardio?.location, 'outdoor');
    expect(run.cardio?.asksEffort, isFalse, reason: 'a run with a pace');
    expect(run.sets.map((s) => s.suggested.seconds), [300, 180]);
    expect(run.sets.last.segment?.zone, 4);
    expect(run.sets.last.segment?.toJson()['pace'], [300, 320]);
    expect(workout.toJson()['zones'], [133, 146, 159, 172]);
  });

  test('a free session carries its goal and no target zone', () {
    WatchSet onlySet(SessionGoal goal) {
      final sheets = buildWorkoutSheets(
        plan: Routine(
          id: 'f1',
          name: 'Treadmill',
          slots: [
            cardioSlot(
              freeCardioSession(CardioModality.treadmill, goal),
              id: 'f1.tm',
              exerciseId: 'tm',
            ),
          ],
        ),
        workout: Workout(id: 'w2', startedAt: watchStart),
        previous: const {},
      );
      final workout = buildWatchWorkout(
        workout: Workout(id: 'w2', startedAt: watchStart),
        name: 'Treadmill',
        sheets: sheets,
        exerciseNames: const {},
        modalities: {sheets.single.key: CardioModality.treadmill},
        zones: HeartZones.fromReserve(resting: 55, max: 185),
        unit: WeightUnit.kg,
      );
      return workout.exercises.single.sets.single;
    }

    final timed = onlySet(const SessionGoal.time(600));
    expect(timed.suggested.seconds, 600);
    expect(timed.segment?.toJson(), {'kind': 'steady', 'goal': 'time'});
    final open = onlySet(const SessionGoal.open());
    expect(open.suggested.seconds, isNull);
    expect(open.segment?.goal, 'none');
  });

  test('the preview names its day; a merged workout its watch ids', () {
    const day = ProgramPosition(
      programId: 'p',
      cycle: 1,
      weekNumber: 3,
      dayId: 'd1',
    );
    final preview = buildWatchWorkout(
      workout: Workout(id: '', startedAt: watchStart, position: day),
      name: 'Push A',
      sheets: watchSheets(),
      exerciseNames: const {},
      unit: WeightUnit.kg,
      day: day,
      aliases: const ['watch-1'],
    ).toJson();
    expect(preview['day'], {
      'program': 'p',
      'cycle': 1,
      'week': 3,
      'day': 'd1',
    });
    expect(watchDayOf(preview['day'])?.dayId, 'd1');
    expect(preview['aliases'], ['watch-1']);
    expect(_build().toJson().containsKey('day'), isFalse);
    expect(_build().toJson().containsKey('aliases'), isFalse);
  });

  test('a preview that comes later changes what is sent; the time not', () {
    final today = WatchState(sentAt: watchStart);
    final later = WatchState(
      sentAt: watchStart.add(const Duration(seconds: 5)),
    );
    expect(later.contentKey, today.contentKey);
    final withPreview = WatchState(sentAt: watchStart, preview: _build());
    expect(withPreview.contentKey, isNot(today.contentKey));
  });

  test('phase cues and the heart primary go to the watch only when set', () {
    WatchWorkout build({
      bool haptics = true,
      bool cues = true,
      bool watchFirst = false,
    }) => buildWatchWorkout(
      workout: Workout(id: 'w1', startedAt: watchStart),
      name: 'Push A',
      sheets: watchSheets(),
      exerciseNames: const {},
      unit: WeightUnit.kg,
      phaseHaptics: haptics,
      phaseCues: cues,
      prefersWatchHeart: watchFirst,
    );
    final plain = build().toJson();
    expect(plain.containsKey('phaseHaptics'), isFalse);
    expect(plain.containsKey('phaseCues'), isFalse);
    expect(plain.containsKey('heartPrimary'), isFalse);
    final set = build(haptics: false, cues: false, watchFirst: true).toJson();
    expect(set['phaseHaptics'], false);
    expect(set['phaseCues'], false);
    expect(set['heartPrimary'], 'watch');
  });
}
