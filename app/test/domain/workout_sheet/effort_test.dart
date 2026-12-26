import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/rep_target.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/workout_sheet.dart';
import 'package:soretoday/domain/workout_sheet/effort.dart';

const _warmup = PlannedSet(type: SetType.warmup);
const _plain = PlannedSet(reps: RepTarget.range(8, 10));
const _withRir = PlannedSet(reps: RepTarget.range(6, 8), rir: 1);

ExerciseSheet _sheet(List<PlannedSet> sets) => buildWorkoutSheets(
  plan: Routine(
    id: 'd',
    name: 'Day',
    slots: [Slot(id: 's', exerciseId: 'press', sets: sets)],
  ),
  workout: Workout(id: 'w', startedAt: DateTime(2026, 12, 5)),
).single;

void main() {
  test('an exercise tracks RIR when a set that counts aims for one', () {
    expect(tracksRir(const [_warmup, _plain, _withRir]), isTrue);
    expect(tracksRir(const [_warmup, _plain]), isFalse);
    expect(tracksRir(const []), isFalse);
  });

  test('an RIR target on a warm-up alone does not make it tracked', () {
    const warmupWithRir = PlannedSet(type: SetType.warmup, rir: 4);

    expect(tracksRir(const [warmupWithRir, _plain]), isFalse);
  });

  test('a setting decides over the plan', () {
    expect(tracksRir(const [_withRir], setting: false), isFalse);
    expect(tracksRir(const [_plain], setting: true), isTrue);
  });

  test('a warm-up never asks for RIR, the other sets of the exercise do', () {
    final sheet = _sheet(const [_warmup, _withRir, _plain]);
    final [warmup, first, second] = sheet.lines;

    expect(asksForRir(sheet, warmup), isFalse);
    expect(asksForRir(sheet, first), isTrue);
    expect(asksForRir(sheet, second), isTrue);
    expect(asksForRir(sheet, warmup, setting: true), isFalse);
    expect(hasRirColumn(sheet), isTrue);
  });

  test('without RIR targets no set asks and the table has no column', () {
    final sheet = _sheet(const [_warmup, _plain]);

    expect(sheet.lines.any((line) => asksForRir(sheet, line)), isFalse);
    expect(hasRirColumn(sheet), isFalse);
    expect(hasRirColumn(_sheet(const [_warmup])), isFalse);
  });

  test('an exercise outside the plan does not ask for RIR', () {
    final sheet = buildWorkoutSheets(
      plan: null,
      workout: Workout(
        id: 'w',
        startedAt: DateTime(2026, 12, 5),
        exercises: [
          WorkoutExercise(
            exerciseId: 'curl',
            sets: [
              LoggedSet(
                type: SetType.working,
                index: 0,
                loggedAt: DateTime(2026, 12, 5),
                weight: 10,
                reps: 12,
                rir: 1,
              ),
            ],
          ),
        ],
      ),
    ).single;

    expect(hasRirColumn(sheet), isFalse);
  });
}
