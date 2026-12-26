import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/watch/watch_commands.dart';
import 'package:soretoday/domain/watch/watch_event.dart';
import 'package:soretoday/domain/workout_sheet.dart';
import 'package:soretoday/features/workout/rest/rest_timer_controller.dart';
import 'package:soretoday/features/workout/workout_controller.dart';

import '../workout_harness.dart';
import 'watch_phone.dart';

const _press = 's.press/press';
const _fly = 's.fly/fly';
const _plank = 's.plank/plank';

/// The watch follows the exercise the lifter works on, not the plan's
/// order (the reported workout: 1, then 3, then back to 2).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late WatchPhone phone;
  late String id;
  late WorkoutController controller;

  WorkoutView view() => phone.container.read(workoutProvider(id)).value!;
  ExerciseSheet sheet(String key) => view().sheetOf(key)!;

  Future<void> logAll(String key, SetEntry entry) async {
    for (final line in sheet(key).lines) {
      await controller.logSet(sheet(key), line, entry);
      await phone.settle();
    }
  }

  setUp(() async {
    final db = await seededWatchDatabase();
    id = await startProgramDay(db);
    phone = WatchPhone(db);
    await phone.link();
    controller = phone.controller(id);
    await phone.container.read(workoutProvider(id).future);
    await logAll(_press, const SetEntry(weight: 60, reps: 8));
  });

  test('opening a card out of order moves the watch to it at once', () async {
    expect(phone.last.workout?.current?.exerciseKey, _fly);
    controller.open(_plank);
    await phone.settle();
    expect(view().focusKey, _plank);
    expect(phone.last.workout?.current?.exerciseKey, _plank);
  });

  test('with the card closed the watch stays on it', () async {
    controller.open(_plank);
    await phone.settle();
    controller.open(null);
    await phone.settle();
    expect(phone.last.workout?.current?.exerciseKey, _plank);
  });

  test('the out-of-order exercise done, focus and card go back to the one '
      'left before it', () async {
    controller.open(_plank);
    await phone.settle();
    await logAll(_plank, const SetEntry(seconds: 30));
    expect(view().openKey, _fly);
    expect(phone.last.workout?.current?.exerciseKey, _fly);
  });

  test('a set the watch logs goes to the exercise it names', () async {
    {
      controller.open(_plank);
      await phone.settle();
      phone.channel.deliver([
        SetLogged(
          id: 'e1',
          at: WorkoutHarness.start.add(const Duration(minutes: 30)),
          workoutId: id,
          set: const WatchSetRef(
            exerciseKey: _fly,
            type: SetType.working,
            index: 0,
          ),
          values: const WatchSetValues(weight: 20, reps: 10),
        ),
      ]);
      await phone.settle();
      expect(sheet(_fly).lines.first.logged?.reps, 10);
      expect(sheet(_plank).lines.first.logged, isNull);
    }
  });

  test('an exercise picked on the watch opens its card on the phone', () async {
    final event = WatchEvent.fromJson({
      'v': 1,
      'id': 'e1',
      'at': '2026-12-05T09:30:00.000Z',
      'kind': 'exerciseOpened',
      'workoutId': id,
      'exerciseKey': _plank,
    });
    expect(event, isA<ExerciseOpened>());
    phone.channel.deliver([event!]);
    await phone.settle();
    expect(view().openKey, _plank);
    expect(phone.last.workout?.current?.exerciseKey, _plank);
  });

  test('an exercise picked on the watch is not opened in another workout '
      'or a finished one', () {
    final event = ExerciseOpened(
      id: 'e1',
      at: WorkoutHarness.start,
      workoutId: id,
      exerciseKey: _plank,
    );
    final sheets = view().sheets;
    expect(
      commandOf(event, workoutId: id, sheets: sheets),
      isA<OpenExerciseCommand>(),
    );
    expect(commandOf(event, workoutId: 'other', sheets: sheets), isNull);
    expect(
      commandOf(
        event,
        workoutId: id,
        sheets: sheets,
        finishedAt: WorkoutHarness.start,
      ),
      isNull,
    );
  });

  test(
    'looking at another card and back moves the watch there and back',
    () async {
      controller.open(_plank);
      await phone.settle();
      expect(phone.last.workout?.current?.exerciseKey, _plank);
      controller.open(_fly);
      await phone.settle();
      expect(phone.last.workout?.current?.exerciseKey, _fly);
    },
  );

  test('a running rest survives switching cards', () async {
    // The last press set started a rest.
    final rest = phone.container.read(restTimerProvider)?.timer;
    expect(rest, isNotNull);
    final ends = phone.last.workout?.restEndsAt;
    expect(ends, isNotNull);
    controller.open(_plank);
    await phone.settle();
    controller.open(_fly);
    await phone.settle();
    expect(phone.container.read(restTimerProvider)?.timer, same(rest));
    expect(phone.last.workout?.restEndsAt, ends);
    expect(phone.last.workout?.current?.exerciseKey, _fly);
  });
}
