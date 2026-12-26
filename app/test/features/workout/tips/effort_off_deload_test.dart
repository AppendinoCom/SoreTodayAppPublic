import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/program_repository.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/features/workout/workout_controller.dart';

import '../watch/watch_phone.dart';
import '../workout_harness.dart';
import 'tips_support.dart';

const _press = 's.press/press';

/// The harness' program with a second week, never marked, whose Bench
/// press aims for RIR 3 and 4: lighter than week 1, so it reads as a
/// deload.
final _twoWeeks = Program.fromJson({
  ...testProgram.toJson(),
  'weeks': [
    <String, Object?>{},
    {
      'patches': {
        's.press': {
          'sets': [
            {'reps': '6-8', 'rir': 3, 'rest': 150},
            {'reps': '8-10', 'rir': 4, 'rest': 120},
          ],
        },
      },
    },
  ],
});

/// A guessed deload week (its kind never set) is still told by the
/// program's stored RIR targets when the lifter does not track effort, and
/// each set still goes lighter by its own target.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<List<num?>> suggestedInWeek2({required bool tracksEffort}) async {
    final db = await seededWatchDatabase();
    await ProgramRepository(db).save(_twoWeeks);
    await SettingsRepository(db).put(AppPrefs.keyTrackEffort, tracksEffort);
    final at = WorkoutHarness.start.subtract(const Duration(days: 3));
    await WorkoutRepository(db).saveAll([
      Workout(
        id: 'earlier',
        startedAt: at,
        completedAt: at.add(const Duration(hours: 1)),
        exercises: [
          WorkoutExercise(
            exerciseId: 'press',
            slotId: 's.press',
            sets: [earlierSet(0, 80, 8, at), earlierSet(1, 80, 10, at)],
          ),
        ],
      ),
    ]);
    final id = (await WorkoutRepository(db).start(
      position: ProgramPosition(
        programId: _twoWeeks.id,
        cycle: 1,
        weekNumber: 2,
        dayId: _twoWeeks.days.first.id,
      ),
      at: WorkoutHarness.start,
    )).id;
    final phone = WatchPhone(db);
    await phone.link();
    phone.controller(id);
    await phone.container.read(workoutProvider(id).future);
    await phone.settle();
    final press = phone.last.workout!.exercises.firstWhere(
      (e) => e.key == _press,
    );
    return [
      for (final set in press.sets)
        if (set.type == SetType.working) set.suggested.weight,
    ];
  }

  test('effort off, a guessed deload still goes lighter set by set, as '
      'with effort on', () async {
    final on = await suggestedInWeek2(tracksEffort: true);
    expect(on, [65, 55]);
    expect(await suggestedInWeek2(tracksEffort: false), on);
  });
}
