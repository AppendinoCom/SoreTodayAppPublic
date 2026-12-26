import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/watch/watch_view.dart';
import 'package:soretoday/domain/workout_sheet.dart';
import 'package:soretoday/features/workout/workout_controller.dart';

import 'watch_phone.dart';

const _press = 's.press/press';

/// What the watch's detail and stats pages show, computed on the phone
/// and sent with the state (docs/watch/protocol.md, `plan`, `ownNote`,
/// `stats`).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late WatchPhone phone;
  late String id;
  late WorkoutController controller;

  WatchExercise press() =>
      phone.last.workout!.exercises.firstWhere((e) => e.key == _press);
  Map<String, Object?> stats() =>
      phone.last.workout!.toJson()['stats']! as Map<String, Object?>;

  setUp(() async {
    final db = await seededWatchDatabase();
    id = await startProgramDay(db);
    phone = WatchPhone(db);
    await phone.link();
    controller = phone.controller(id);
    await phone.container.read(workoutProvider(id).future);
    await phone.settle();
  });

  test('the plan of the working sets travels, warm-ups left out', () {
    expect(press().plan?.toJson(), {'sets': 2, 'rir': 0, 'rirMax': 1});
  });

  test('the note the phone’s card shows is the one the watch gets', () async {
    expect(press().ownNote, isNull);
    await controller.saveNote('press', 'Elbows 45°');
    await phone.settle();
    phone.now = phone.now.add(const Duration(minutes: 1));
    await controller.saveNote('press', '  Seat on 4  ');
    await phone.settle();
    final card = phone.container.read(workoutProvider(id)).value!;
    expect(press().ownNote, card.notes['press']!.first.text);
    expect(press().ownNote, 'Seat on 4', reason: 'the newest, as on the card');
    expect(press().toJson()['ownNote'], 'Seat on 4');
  });

  test('stats count working sets only, done of all', () async {
    final before = stats();
    expect(before['setsDone'], 0);
    expect(before['volumeKg'], 0);
    final view = await phone.container.read(workoutProvider(id).future);
    final sheet = view.sheetOf(_press)!;
    SetLine line(SetType type) => sheet.lines.firstWhere((l) => l.type == type);
    await controller.logSet(
      sheet,
      line(SetType.warmup),
      const SetEntry(weight: 20, reps: 8),
    );
    await controller.logSet(
      sheet,
      line(SetType.working),
      const SetEntry(weight: 60, reps: 8),
    );
    await phone.settle();
    final after = stats();
    expect(after['setsDone'], 1, reason: 'the warm-up does not count');
    expect(after['volumeKg'], 480);
    expect(after['setsTotal'], before['setsTotal']);
  });
}
