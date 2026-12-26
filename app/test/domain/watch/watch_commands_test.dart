import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/watch/watch_commands.dart';
import 'package:soretoday/domain/watch/watch_event.dart';

import 'watch_fixtures.dart';

const _press = 'd1.press/press';

SetLogged _logged(int index, {DateTime? at, String workoutId = 'w1'}) =>
    SetLogged(
      id: 'e$index',
      at: at ?? watchStart.add(const Duration(minutes: 10)),
      workoutId: workoutId,
      set: WatchSetRef(
        exerciseKey: _press,
        type: SetType.working,
        index: index,
      ),
      values: const WatchSetValues(weight: 32.5, reps: 8),
    );

void main() {
  test('a set logged on the watch logs that line of the phone', () {
    final command =
        commandOf(_logged(1), workoutId: 'w1', sheets: watchSheets())!
            as LogSetCommand;
    expect(command.sheet.key, _press);
    expect((command.line.type, command.line.index), (SetType.working, 1));
    expect(command.values.weight, 32.5);
  });

  test('an edit after a phone change loses; an earlier phone log does not', () {
    final phoneEdit = watchSheets(
      logged: [
        loggedSet(
          SetType.working,
          0,
          weight: 30,
          reps: 8,
          modifiedAt: watchStart.add(const Duration(minutes: 20)),
        ),
      ],
    );
    expect(commandOf(_logged(0), workoutId: 'w1', sheets: phoneEdit), isNull);
    final earlier = watchSheets(
      logged: [loggedSet(SetType.working, 0, weight: 30, reps: 8)],
    );
    expect(
      commandOf(_logged(0), workoutId: 'w1', sheets: earlier),
      isA<LogSetCommand>(),
    );
  });

  test('nothing for another workout, an unknown set or an empty log', () {
    final sheets = watchSheets();
    expect(
      commandOf(
        _logged(0, workoutId: 'w2'),
        workoutId: 'w1',
        sheets: sheets,
      ),
      isNull,
    );
    expect(commandOf(_logged(5), workoutId: 'w1', sheets: sheets), isNull);
    final empty = SetLogged(
      id: 'e',
      at: watchStart,
      workoutId: 'w1',
      set: const WatchSetRef(
        exerciseKey: _press,
        type: SetType.working,
        index: 0,
      ),
      values: const WatchSetValues(),
    );
    expect(commandOf(empty, workoutId: 'w1', sheets: sheets), isNull);
  });

  test('a skipped set logs nothing; a skipped exercise is passed on', () {
    final sheets = watchSheets();
    final skippedSet = SetSkipped(
      id: 'e',
      at: watchStart,
      workoutId: 'w1',
      set: const WatchSetRef(
        exerciseKey: _press,
        type: SetType.working,
        index: 0,
      ),
    );
    expect(commandOf(skippedSet, workoutId: 'w1', sheets: sheets), isNull);
    final skip = ExerciseSkipped(
      id: 'e',
      at: watchStart,
      workoutId: 'w1',
      exerciseKey: 'd1.curl/curl',
    );
    final command =
        commandOf(skip, workoutId: 'w1', sheets: sheets)!
            as SkipExerciseCommand;
    expect(command.sheet.exerciseId, 'curl');
  });

  test('an exercise completed on the watch completes it on the phone', () {
    final at = watchStart.add(const Duration(minutes: 20));
    ExerciseCompleted completed(String workoutId) => ExerciseCompleted(
      id: 'e',
      at: at,
      workoutId: workoutId,
      exerciseKey: _press,
    );
    final started = watchSheets(logged: [loggedSet(SetType.working, 0)]);
    final command =
        commandOf(completed('w1'), workoutId: 'w1', sheets: started)!
            as CompleteExerciseCommand;
    expect((command.sheet.key, command.at), (_press, at));
    expect(
      commandOf(completed('w2'), workoutId: 'w1', sheets: started),
      isNull,
      reason: 'another workout',
    );
    final already = watchSheets(
      logged: [loggedSet(SetType.working, 0)],
      pressCompletedAt: watchStart,
    );
    expect(
      commandOf(completed('w1'), workoutId: 'w1', sheets: already),
      isNull,
      reason: 'completed on the phone meanwhile',
    );
  });

  test('finishes once, and keeps whether the watch saved to Health', () {
    final finish = WorkoutFinished(
      id: 'e',
      at: watchStart.add(const Duration(hours: 1)),
      workoutId: 'w1',
      healthSaved: true,
    );
    final command =
        commandOf(finish, workoutId: 'w1', sheets: watchSheets())!
            as FinishWorkoutCommand;
    expect(command.healthSaved, isTrue);
    expect(command.at, finish.at);
    expect(
      commandOf(
        finish,
        workoutId: 'w1',
        sheets: watchSheets(),
        finishedAt: watchStart,
      ),
      isNull,
    );
  });

  test('a session start claims Health; Start only without a workout', () {
    final started = SessionStarted(id: 'e', at: watchStart, workoutId: 'w1');
    expect(
      (commandOf(started, workoutId: 'w1', sheets: const [])!
              as ClaimHealthCommand)
          .workoutId,
      'w1',
    );
    final start = StartRequested(id: 'e', at: watchStart);
    expect(
      commandOf(start, workoutId: null, sheets: const []),
      isA<StartTodayCommand>(),
    );
    expect(commandOf(start, workoutId: 'w1', sheets: watchSheets()), isNull);
  });

  test('an added set and a swap go to the exercise they name', () {
    final sheets = watchSheets();
    final added = SetAdded(
      id: 'e',
      at: watchStart,
      workoutId: 'w1',
      exerciseKey: _press,
      type: SetType.working,
    );
    final add =
        commandOf(added, workoutId: 'w1', sheets: sheets)! as AddSetCommand;
    expect((add.sheet.key, add.type), (_press, SetType.working));
    ExerciseSwapped swap(String to) => ExerciseSwapped(
      id: 'e',
      at: watchStart,
      workoutId: 'w1',
      exerciseKey: _press,
      exerciseId: to,
    );
    final swapped =
        commandOf(swap('dips'), workoutId: 'w1', sheets: sheets)!
            as SwapExerciseCommand;
    expect(swapped.exerciseId, 'dips');
    expect(commandOf(swap('press'), workoutId: 'w1', sheets: sheets), isNull);
    expect(commandOf(swap('dips'), workoutId: 'w2', sheets: sheets), isNull);
  });

  test('a new kind of event round-trips through JSON', () {
    final event = ExerciseSwapped(
      id: 'e',
      at: watchStart,
      workoutId: 'w1',
      exerciseKey: _press,
      exerciseId: 'dips',
    );
    final back = WatchEvent.fromJson(event.toJson())! as ExerciseSwapped;
    expect((back.exerciseKey, back.exerciseId), (_press, 'dips'));
    final added = SetAdded(
      id: 'e',
      at: watchStart,
      workoutId: 'w1',
      exerciseKey: _press,
      type: SetType.warmup,
    );
    expect(
      (WatchEvent.fromJson(added.toJson())! as SetAdded).type,
      SetType.warmup,
    );
  });

  test('a workout the watch started alone is made, asked about or known', () {
    expect(watchStartOf(known: false, openWorkoutId: null), WatchStart.create);
    expect(watchStartOf(known: false, openWorkoutId: 'w1'), WatchStart.ask);
    expect(watchStartOf(known: true, openWorkoutId: 'w1'), WatchStart.none);
  });

  test('events of a merged watch workout count for the phone workout', () {
    final event = _logged(1, workoutId: 'watch-1');
    expect(commandOf(event, workoutId: 'w1', sheets: watchSheets()), isNull);
    expect(
      commandOf(
        event,
        workoutId: 'w1',
        sheets: watchSheets(),
        aliases: {'watch-1'},
      ),
      isA<LogSetCommand>(),
    );
  });

  test('a start made alone round-trips with its day', () {
    final event = WorkoutStarted(
      id: 'e9',
      at: watchStart,
      workoutId: 'watch-1',
      day: const ProgramPosition(
        programId: 'p',
        cycle: 2,
        weekNumber: 3,
        dayId: 'd1',
      ),
    );
    final back = WatchEvent.fromJson(event.toJson())! as WorkoutStarted;
    expect(back.workoutId, 'watch-1');
    expect(back.day?.weekNumber, 3);
    expect(back.day?.dayId, 'd1');
    expect(back.day?.cycle, 2);
    expect(commandOf(back, workoutId: null, sheets: const []), isNull);
  });
}
