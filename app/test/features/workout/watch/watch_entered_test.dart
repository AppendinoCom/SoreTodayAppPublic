import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/watch/watch_event.dart';
import 'package:soretoday/domain/watch/watch_view.dart';
import 'package:soretoday/features/workout/entered_sets.dart';
import 'package:soretoday/features/workout/workout_controller.dart';

import '../workout_harness.dart';
import 'watch_phone.dart';

const _press = 's.press/press';
const _first = (type: SetType.working, index: 0);
const _second = (type: SetType.working, index: 1);

/// A weight or reps typed into the phone's row of a set not ticked yet
/// reaches the watch as that set's `entered`, once typing pauses or the
/// field is left (docs/watch/protocol.md, `entered`).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late WatchPhone phone;
  late String id;

  EnteredSets typing() =>
      phone.container.read(enteredSetsProvider(id).notifier);
  WatchExercise press() =>
      phone.last.workout!.exercises.firstWhere((e) => e.key == _press);
  WatchSet working(int index) => press().sets.firstWhere(
    (s) => s.type == SetType.working && s.index == index,
  );

  setUp(() async {
    final db = await seededWatchDatabase();
    id = await startProgramDay(db);
    phone = WatchPhone(db);
    // Typing never pauses long enough by itself here: what counts is
    // leaving the field (the pause has its own test below).
    await phone.link(
      overrides: [
        enteredPauseProvider.overrideWithValue(const Duration(hours: 1)),
      ],
    );
    phone.controller(id);
    await phone.container.read(workoutProvider(id).future);
    await phone.settle();
  });

  test('typed and left: the watch gets it for that set, on the wheel too, '
      'and it is in the state as `entered`', () async {
    typing().type(_press, _first, const SetEntry(weight: 71.3, reps: 6));
    await phone.settle();
    expect(working(0).entered, isNull, reason: 'still typing');
    typing().settle(_press, _first);
    await phone.settle();
    expect(working(0).entered?.weight, 71.3);
    expect(working(0).entered?.reps, 6);
    expect(working(0).toJson()['entered'], {'weight': 71.3, 'reps': 6});
    expect(press().crownWeights, contains(71.3), reason: 'off the grid');
    expect(phone.last.workout!.current?.index, 0);
  });

  test('cleared on the phone: the watch is back to its own start', () async {
    typing()
      ..type(_press, _first, const SetEntry(weight: 70))
      ..settle(_press, _first);
    await phone.settle();
    expect(working(0).entered?.weight, 70);
    typing()
      ..type(_press, _first, const SetEntry())
      ..settle(_press, _first);
    await phone.settle();
    expect(working(0).entered, isNull);
    expect(working(0).toJson().containsKey('entered'), isFalse);
  });

  test('RIR alone is nothing entered', () async {
    typing()
      ..type(_press, _first, const SetEntry(rir: 2))
      ..settle(_press, _first);
    await phone.settle();
    expect(working(0).entered, isNull);
  });

  test('typed for a later set: the current one is left alone', () async {
    typing()
      ..type(_press, _second, const SetEntry(weight: 80, reps: 5))
      ..settle(_press, _second);
    await phone.settle();
    expect(working(0).entered, isNull);
    expect(working(1).entered?.weight, 80);
    expect(phone.last.workout!.current?.index, 0);
  });

  test('confirmed on the watch: the typed values are logged and the set '
      'carries nothing entered any more', () async {
    typing()
      ..type(_press, _first, const SetEntry(weight: 71.3, reps: 6))
      ..settle(_press, _first);
    await phone.settle();
    final sent = working(0).entered!;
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
        values: WatchSetValues(weight: sent.weight, reps: sent.reps),
      ),
    ]);
    await phone.settle();
    final logged = phone.container
        .read(workoutProvider(id))
        .value!
        .sheetOf(_press)!
        .lines
        .firstWhere((l) => l.type == SetType.working)
        .logged;
    expect(logged?.weight, 71.3);
    expect(logged?.reps, 6);
    expect(working(0).logged?.weight, 71.3);
    expect(working(0).entered, isNull, reason: 'logged: nothing typed');
  });

  test('a row that went away tells the watch at once', () async {
    typing()
      ..type(_press, _first, const SetEntry(weight: 70))
      ..settle(_press, _first);
    await phone.settle();
    typing().forget(_press, _first);
    await phone.settle();
    expect(working(0).entered, isNull);
  });

  testWidgets('typing counts once it pauses, so a half-typed value never '
      'counts', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final notifier = container.read(enteredSetsProvider('w').notifier);
    EnteredValues now() => container.read(enteredSetsProvider('w'));

    notifier.type('a', _first, const SetEntry(weight: 2));
    await tester.pump(const Duration(milliseconds: 300));
    notifier.type('a', _first, const SetEntry(weight: 22));
    await tester.pump(const Duration(milliseconds: 600));
    expect(now(), isEmpty, reason: 'the pause started again at "22"');
    await tester.pump(const Duration(milliseconds: 200));
    expect(now()['a']?[_first]?.weight, 22);

    notifier.type('a', _first, null);
    await tester.pump(const Duration(milliseconds: 100));
    expect(now()['a']?[_first]?.weight, 22, reason: 'clearing pauses too');
    await tester.pump(const Duration(seconds: 1));
    expect(now(), isEmpty);
  });
}
