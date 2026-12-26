import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/rep_target.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/plates/bar_kind.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/domain/tips/weight_tips.dart';
import 'package:soretoday/domain/workout_sheet.dart';
import 'package:soretoday/domain/workout_sheet/sheet_tips.dart';

final _now = DateTime.utc(2026, 12, 5, 18);

const _warmup = PlannedSet(type: SetType.warmup);
const _work = PlannedSet(reps: RepTarget.range(6, 8), rir: 1);
const _plain = PlannedSet(reps: RepTarget.range(10, 12));
const _drop = PlannedSet(type: SetType.drop, weightChange: '-25%');

const _press = Exercise(id: 'press', name: 'Bench press');

LoggedSet _set(
  SetType type,
  int index, {
  num weight = 80,
  int reps = 8,
  int daysAgo = 0,
}) => LoggedSet(
  type: type,
  index: index,
  loggedAt: _now.subtract(Duration(days: daysAgo)),
  weight: weight,
  reps: reps,
);

/// The sheet of a slot with [sets], with [logged] done of it today.
ExerciseSheet _sheet(
  List<PlannedSet> sets, {
  List<LoggedSet> logged = const [],
  bool isSkipped = false,
  SetInputMode inputMode = SetInputMode.numeric,
  Map<SetType, int> extraSets = const {},
}) => buildWorkoutSheets(
  plan: Routine(
    id: 'd',
    name: 'Day',
    slots: [
      Slot(id: 's', exerciseId: 'press', sets: sets, inputMode: inputMode),
    ],
  ),
  workout: Workout(
    id: 'w',
    startedAt: _now,
    exercises: [
      WorkoutExercise(
        exerciseId: 'press',
        slotId: 's',
        sets: logged,
        isSkipped: isSkipped,
        extraSets: extraSets,
      ),
    ],
  ),
).single;

/// One earlier workout, three days ago, with these working sets.
TrainingHistory _history(List<(num, int)> working, {int daysAgo = 3}) =>
    TrainingHistory(
      workouts: [
        Workout(
          id: 'before',
          startedAt: _now.subtract(Duration(days: daysAgo)),
          exercises: [
            WorkoutExercise(
              exerciseId: 'press',
              slotId: 's',
              sets: [
                for (final (index, (weight, reps)) in working.indexed)
                  _set(
                    SetType.working,
                    index,
                    weight: weight,
                    reps: reps,
                    daysAgo: daysAgo,
                  ),
              ],
            ),
          ],
        ),
      ],
      lastTrainedAt: _now.subtract(Duration(days: daysAgo)),
    );

String? _tagOf(SetLine? line) =>
    line == null ? null : '${line.type.name}-${line.index}';

void main() {
  group('nextLine', () {
    test('is the first set while nothing is logged', () {
      expect(_tagOf(nextLine(_sheet(const [_warmup, _work]))), 'warmup-0');
    });

    test('is the first open set after the last one logged', () {
      final sheet = _sheet(
        const [_warmup, _work, _work, _drop],
        logged: [_set(SetType.warmup, 0), _set(SetType.working, 0)],
      );

      expect(_tagOf(nextLine(sheet)), 'working-1');
    });

    test('leaves a warm-up that was passed over behind', () {
      final sheet = _sheet(
        const [_warmup, _warmup, _work, _work],
        logged: [_set(SetType.working, 0)],
      );

      expect(_tagOf(nextLine(sheet)), 'working-1');
    });

    test('goes back to a set that counts and was left out', () {
      final sheet = _sheet(
        const [_warmup, _work, _work],
        logged: [_set(SetType.working, 1)],
      );

      expect(_tagOf(nextLine(sheet)), 'working-0');
    });

    test('is none when every set that counts is logged', () {
      final sheet = _sheet(
        const [_warmup, _work],
        logged: [_set(SetType.working, 0)],
      );

      expect(nextLine(sheet), isNull);
      expect(isNextLine(sheet, sheet.lines.first), isFalse);
    });

    test('is none on an exercise the lifter passed on', () {
      expect(nextLine(_sheet(const [_work], isSkipped: true)), isNull);
    });

    test('isNextLine tells the row that is up from the others', () {
      final sheet = _sheet(const [_warmup, _work]);

      expect(isNextLine(sheet, sheet.lines[0]), isTrue);
      expect(isNextLine(sheet, sheet.lines[1]), isFalse);
    });
  });

  group('barOf', () {
    final sheet = _sheet(const [_work]);

    test('names the bar of an exercise loaded with plates', () {
      expect(barOf(sheet, _press, const AppPrefs()), BarKind.barbell);
    });

    test('is none with the plates calculator switched off', () {
      const off = AppPrefs(showPlatesCalculator: false);

      expect(barOf(sheet, _press, off), isNull);
    });

    test('is none for a cable exercise, an unknown one and one logged '
        'by text', () {
      const fly = Exercise(id: 'fly', name: 'Cable fly');
      final text = _sheet(const [_work], inputMode: SetInputMode.text);

      expect(barOf(sheet, fly, const AppPrefs()), isNull);
      expect(barOf(sheet, null, const AppPrefs()), isNull);
      expect(barOf(text, _press, const AppPrefs()), isNull);
    });
  });

  group('sheetTips', () {
    SlotTips tips(
      ExerciseSheet sheet, {
      AppPrefs prefs = const AppPrefs(),
      TrainingHistory? history,
      WeekEffort week = WeekEffort.none,
    }) => sheetTips(
      sheet,
      exercise: _press,
      prefs: prefs,
      history: history ?? _history([(80, 8), (80, 7)]),
      now: _now,
      week: week,
    );

    test('suggests from the history of the exercise in its slot', () {
      final sheet = _sheet(const [_warmup, _work, _work]);
      final found = tips(sheet);

      expect(found.sets, hasLength(3));
      expect(
        tipOfLine(found, sheet.lines[1])!.reason,
        TipReason.historyIncrease,
      );
      expect(tipOfLine(found, sheet.lines[1])!.weight, 82.5);
      expect(tipOfLine(found, sheet.lines[2])!.reason, TipReason.aimHigher);
    });

    test('follows what is logged today', () {
      final sheet = _sheet(
        const [_work, _work],
        logged: [_set(SetType.working, 0, weight: 85, reps: 8)],
      );

      final second = tipOfLine(tips(sheet), sheet.lines[1])!;
      expect(second.reason, TipReason.sessionCarry);
      expect(second.weight, 85);
    });

    test('rounds to the plates of the bar, or to the unit step without '
        'the calculator', () {
      const fine = AppPrefs(
        plates: PlatesConfig(plates: [20, 10, 5, 2.5, 1.25, 0.5]),
      );
      final sheet = _sheet(const [_warmup, _work]);
      final history = _history([(81, 7)]);

      // 60 % of 81 kg is 48.6: with half-kilo plates 48.5, by steps 47.5.
      expect(
        tipOfLine(
          tips(sheet, prefs: fine, history: history),
          sheet.lines[0],
        )!.weight,
        48.5,
      );
      expect(
        tipOfLine(
          tips(
            sheet,
            prefs: fine.withChanges({AppPrefs.keyShowPlatesCalculator: false}),
            history: history,
          ),
          sheet.lines[0],
        )!.weight,
        47.5,
      );
    });

    test('has nothing with the tips switched off, for a skipped exercise '
        'and outside the plan', () {
      const off = AppPrefs(showProgressTips: false);
      final outside = buildWorkoutSheets(
        plan: null,
        workout: Workout(
          id: 'w',
          startedAt: _now,
          exercises: [
            WorkoutExercise(
              exerciseId: 'press',
              sets: [_set(SetType.working, 0)],
            ),
          ],
        ),
      ).single;

      expect(tips(_sheet(const [_work]), prefs: off).sets, isEmpty);
      expect(tips(_sheet(const [_work], isSkipped: true)).sets, isEmpty);
      expect(tips(outside).sets, isEmpty);
    });

    test('tells of a deload and of a break', () {
      const light = PlannedSet(reps: RepTarget.range(6, 8), rir: 3);

      expect(
        tips(
          _sheet(const [light]),
          week: const WeekEffort(previousRir: 1),
        ).deloadRir,
        3,
      );
      expect(tips(_sheet(const [light])).deloadRir, isNull);
      expect(
        tips(
          _sheet(const [_work]),
          history: _history([(80, 8)], daysAgo: 14),
        ).breakDays,
        14,
      );
    });

    test('a set on top of the plan has no tip', () {
      final sheet = _sheet(
        const [_work],
        extraSets: const {SetType.working: 1},
      );

      expect(sheet.lines.last.isExtra, isTrue);
      expect(tipOfLine(tips(sheet), sheet.lines.last), isNull);
    });

    test('a warm-up whose plan names its reps keeps them; one without '
        'gets the reps of the tips', () {
      const planned = PlannedSet(
        type: SetType.warmup,
        reps: RepTarget.range(8, 10),
      );
      const worded = PlannedSet(
        type: SetType.warmup,
        reps: RepTarget.text('a few'),
      );
      final sheet = _sheet(const [planned, worded, _warmup, _work]);
      final found = tips(sheet);

      final first = tipOfLine(found, sheet.lines[0])!;
      expect((first.repsMin, first.repsMax), (8, 10));
      expect(first.weight, found.of(SetType.warmup, 0)!.weight);
      expect(first.reason, TipReason.warmup);
      // Reps in words are not a number to aim for: the weight alone.
      final second = tipOfLine(found, sheet.lines[1])!;
      expect((second.repsMin, second.repsMax), (null, null));
      final third = tipOfLine(found, sheet.lines[2])!;
      expect((third.repsMin, third.repsMax), (3, 4));
    });
  });

  group('tipRir', () {
    const tip = SetTip(
      type: SetType.working,
      index: 0,
      reason: TipReason.derived,
      weight: 60,
      rir: 0,
    );

    test('a warm-up never names RIR, whatever the tip carries', () {
      final sheet = _sheet(const [_warmup, _work]);

      expect(tipRir(sheet, sheet.lines[0], tip), isNull);
    });

    test('an exercise that does not track RIR never names it: not on a '
        'working set, not on a drop set', () {
      final sheet = _sheet(const [_warmup, _plain, _drop]);

      for (final line in sheet.lines) {
        expect(tipRir(sheet, line, tip), isNull, reason: line.type.name);
      }
    });

    test('a set extension of an exercise that tracks RIR names the tip\'s '
        'RIR; a set whose plan states it does not repeat it', () {
      final sheet = _sheet(const [_warmup, _work, _drop]);

      expect(tipRir(sheet, sheet.lines[2], tip), 0);
      expect(tipRir(sheet, sheet.lines[1], tip), isNull);
    });
  });

  group('tipTrend', () {
    SetTip tip(double weight, double? base, {SetType type = SetType.working}) =>
        SetTip(
          type: type,
          index: 0,
          reason: TipReason.aimHigher,
          weight: weight,
          baseWeight: base,
        );

    test('is up, down or steady by the change of weight', () {
      expect(tipTrend(tip(82.5, 80)), TipTrend.up);
      expect(tipTrend(tip(77.5, 80)), TipTrend.down);
      expect(tipTrend(tip(80, 80)), TipTrend.steady);
      expect(tipTrend(tip(80, null)), TipTrend.steady);
    });

    test('a warm-up and a set extension are steady: they follow the '
        'working weight', () {
      expect(tipTrend(tip(40, 50, type: SetType.warmup)), TipTrend.steady);
      expect(tipTrend(tip(60, 80, type: SetType.drop)), TipTrend.steady);
    });
  });
}
