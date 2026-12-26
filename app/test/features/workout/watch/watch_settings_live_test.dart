import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/prefs_provider.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/domain/tips/tip.dart';
import 'package:soretoday/features/workout/tips/tip_providers.dart';
import 'package:soretoday/features/workout/workout_controller.dart';

import '../workout_harness.dart';
import 'watch_phone.dart';

const _press = 's.press/press';

/// A setting changed in the middle of a workout reaches the phone's tips
/// and the watch at once, without starting the workout again.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late WatchPhone phone;
  late String id;

  setUp(() async {
    final db = await seededWatchDatabase();
    final before = WorkoutHarness.start.subtract(const Duration(days: 4));
    LoggedSet set(int index) => LoggedSet(
      type: SetType.working,
      index: index,
      loggedAt: before,
      weight: 61,
      reps: 8,
    );
    await WorkoutRepository(db).saveAll([
      Workout(
        id: 'last-week',
        startedAt: before,
        completedAt: before.add(const Duration(hours: 1)),
        position: const ProgramPosition(
          programId: 'p',
          cycle: 1,
          weekNumber: 1,
          dayId: 'd1',
        ),
        exercises: [
          WorkoutExercise(
            exerciseId: 'press',
            slotId: 's.press',
            sets: [set(0), set(1)],
          ),
        ],
      ),
    ]);
    id = await startProgramDay(db);
    phone = WatchPhone(db);
    await phone.link();
    phone.controller(id);
    await phone.container.read(workoutProvider(id).future);
    await phone.settle();
  });

  Future<void> change(String key, Object value) async {
    await phone.container.read(prefsProvider.notifier).set(key, value);
    await phone.settle();
  }

  List<double> crown() => phone.last.workout!.exercises
      .firstWhere((e) => e.key == _press)
      .crownWeights;

  test('the step of suggestions reaches the watch at once', () async {
    expect(crown(), containsAll([35.0, 37.5, 40.0]));
    expect(crown(), isNot(contains(38.0)));
    await change(AppPrefs.keyWeightStep, 'fine');
    // 0.5 kg steps, on a bar too: no gym lists its plates here.
    expect(crown(), containsAll([37.5, 38.0, 38.5]));
  });

  test('with a picked step on a bar the wheel walks that step, the same '
      'weights as the phone\'s tips', () async {
    await change(AppPrefs.keyWeightStep, 'whole');
    final tips = phone.container
        .read(sheetTipsProvider((workoutId: id, sheetKey: _press)))
        .sets;
    // The warm-up on whole kilos: 37 kg, not the 37.5 the plates make.
    expect(tips.first?.weight, 37);
    expect(crown(), containsAll([36.0, 37.0, 38.0, 61.0, 62.0, 63.0]));
    expect(crown(), isNot(contains(37.5)));
    expect(crown(), isNot(contains(62.5)));
  });

  test('the weight unit reaches the watch at once', () async {
    expect(phone.last.workout!.unit.name, 'kg');
    await change(AppPrefs.keyWeightUnit, 'lb');
    expect(phone.last.workout!.unit.name, 'lb');
  });

  test('tips are counted again with the new setting', () async {
    SlotTips? tips() => phone.container.read(
      sheetTipsProvider((workoutId: id, sheetKey: _press)),
    );
    expect(
      tips()!.sets.first?.weight,
      37.5,
      reason: '60 % of 62.5 on a 20 kg bar, 1.25 kg plates',
    );
    await change(AppPrefs.keyWeightStep, 'whole');
    expect(tips()!.sets.first?.weight, 37);
  });
}
