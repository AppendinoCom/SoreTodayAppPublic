import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/watch/watch_commands.dart';
import 'package:soretoday/domain/watch/watch_event.dart';
import 'package:soretoday/domain/watch/watch_view.dart';
import 'package:soretoday/features/workout/set_start.dart';
import 'package:soretoday/features/workout/workout_controller.dart';

import '../workout_harness.dart';
import 'watch_phone.dart';

const _press = 's.press/press';

/// Last time against today's suggestion: picked with one tap on the
/// watch, the phone's rows start from the same values.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late WatchPhone phone;
  late String id;

  WorkoutView view() => phone.container.read(workoutProvider(id)).value!;
  WatchExercise press() =>
      phone.last.workout!.exercises.firstWhere((e) => e.key == _press);
  WatchSet working() =>
      press().sets.firstWhere((s) => s.type == SetType.working);

  StartChosen chosen(String source) =>
      WatchEvent.fromJson({
            'v': 1,
            'id': 'e-$source',
            'at': WorkoutHarness.start
                .add(const Duration(minutes: 6))
                .toUtc()
                .toIso8601String(),
            'kind': 'startChosen',
            'workoutId': id,
            'exerciseKey': _press,
            'source': source,
          })!
          as StartChosen;

  SetEntry? rowStart() {
    final sheet = view().sheetOf(_press)!;
    final line = sheet.lines.firstWhere((l) => l.type == SetType.working);
    return phone.container.read(
      pickedStartProvider((workoutId: id, sheet: sheet, line: line)),
    );
  }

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

  test('the watch gets last time and the suggestion apart', () {
    expect(working().last?.weight, 61);
    expect(working().suggested.weight, isNot(61));
    expect(press().start, isNull, reason: 'nothing picked: the default');
    expect(press().toJson().containsKey('start'), isFalse);
  });

  test('last time picked on the watch: the phone row and the next state '
      'start from it', () async {
    expect(rowStart(), isNull, reason: 'the phone row keeps its own');
    phone.channel.deliver([chosen('last')]);
    await phone.settle();
    expect(view().starts[_press], StartSource.last);
    expect(press().start, StartSource.last);
    expect(press().toJson()['start'], 'last');
    expect(rowStart()?.weight, 61);
    expect(rowStart()?.reps, 8);
  });

  test(
    'the suggestion picked: the row starts from the watch’s suggestion',
    () async {
      phone.channel.deliver([chosen('suggested')]);
      await phone.settle();
      expect(rowStart()?.weight, working().suggested.weight);
      expect(rowStart()?.reps, working().suggested.reps);
    },
  );

  test(
    'an unknown source, another workout or a finished one: nothing',
    () async {
      expect(
        WatchEvent.fromJson({
          'v': 1,
          'id': 'x',
          'at': '2026-12-05T09:30:00.000Z',
          'kind': 'startChosen',
          'workoutId': id,
          'exerciseKey': _press,
          'source': 'yesterday',
        }),
        isNull,
      );
      final sheets = view().sheets;
      final event = chosen('last');
      expect(
        commandOf(event, workoutId: id, sheets: sheets),
        isA<ChooseStartCommand>(),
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
    },
  );

  test('a weight picked on the watch’s wheel is the weight logged', () async {
    final picked = press().crownWeights.last;
    phone.channel.deliver([
      SetLogged(
        id: 'e1',
        at: WorkoutHarness.start.add(const Duration(minutes: 6)),
        workoutId: id,
        set: const WatchSetRef(
          exerciseKey: _press,
          type: SetType.working,
          index: 0,
        ),
        values: WatchSetValues(weight: picked, reps: 7),
      ),
    ]);
    await phone.settle();
    final logged = view()
        .sheetOf(_press)!
        .lines
        .firstWhere((l) => l.type == SetType.working)
        .logged;
    expect(logged?.weight, picked);
    expect(logged?.reps, 7);
  });
}
