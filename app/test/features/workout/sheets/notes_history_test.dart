import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/notes/note_order.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/features/workout/exercise_card_intro.dart';

import '../workout_harness.dart';

const _noTimer = {AppPrefs.keyTimerEnabled: false};

ExerciseNote _note(String text, int day) => ExerciseNote(
  exerciseId: 'press',
  text: text,
  createdAt: DateTime.utc(2026, 11, day, 9),
);

LoggedSet _set(SetType type, int index, double kg, int reps, {double? rir}) =>
    LoggedSet(
      type: type,
      index: index,
      weight: kg,
      reps: reps,
      rir: rir,
      loggedAt: DateTime.utc(2026, 11, 20, 9),
    );

Future<List<ExerciseNote>> _stored(WorkoutHarness h) async =>
    orderedNotes(await ExerciseRepository(h.db).notesOf({'press'}));

String _cardNote(WidgetTester tester) =>
    tester.widget<OwnNoteLine>(find.byType(OwnNoteLine)).note.text;

Finder _inSheet(String text) =>
    find.descendant(of: find.byType(BottomSheet), matching: find.text(text));

void main() {
  testWidgets('a long press and a drag picks the note the card shows', (
    tester,
  ) async {
    final h = WorkoutHarness(tester);
    await h.open(
      prefs: _noTimer,
      seed: (_) =>
          ExerciseRepository(h.db)
              .saveNotes([_note('Seat on 4', 1), _note('Pins at 6', 2)]),
    );
    // Before any order, the newest note is first, as it always was.
    expect(_cardNote(tester), 'Pins at 6');

    await h.openMenuOf('Bench press', 'Notes · 2');
    final from = tester.getCenter(find.text('Seat on 4').last);
    final to = tester.getCenter(find.text('Pins at 6').last);
    final drag = await tester.startGesture(from);
    await tester.pump(const Duration(seconds: 1));
    for (var step = 1; step <= 10; step++) {
      await drag.moveTo(
        Offset.lerp(from, to - const Offset(0, 30), step / 10)!,
      );
      await tester.pump(const Duration(milliseconds: 30));
    }
    await drag.up();
    await tester.pumpAndSettle();

    expect(
      [for (final note in await _stored(h)) (note.text, note.sortOrder)],
      [('Seat on 4', 0), ('Pins at 6', 1)],
    );
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(_cardNote(tester), 'Seat on 4');

    // A new note goes first: it is the one the card shows.
    await h.openMenuOf('Bench press', 'Add note');
    await tester.enterText(find.byType(TextField).last, 'Grip wider');
    await h.tap(find.text('Save'));
    expect(_cardNote(tester), 'Grip wider');
    expect(
      [for (final note in await _stored(h)) note.text],
      ['Grip wider', 'Seat on 4', 'Pins at 6'],
    );

    // Editing a note keeps its place.
    await h.tap(find.text('Grip wider'));
    await h.tap(find.byTooltip('Edit note').at(1));
    await tester.enterText(find.byType(TextField).last, 'Seat on 5');
    await h.tap(find.text('Save'));
    expect(_cardNote(tester), 'Grip wider');
    expect(
      [for (final note in await _stored(h)) note.text],
      ['Grip wider', 'Seat on 5', 'Pins at 6'],
    );
  });

  testWidgets('the menu opens every earlier workout of the exercise', (
    tester,
  ) async {
    final h = WorkoutHarness(tester);
    await h.open(
      prefs: _noTimer,
      seed: (_) => WorkoutRepository(h.db).saveAll([
        Workout(
          id: 'earlier',
          startedAt: DateTime.utc(2026, 11, 20, 9),
          completedAt: DateTime.utc(2026, 11, 20, 10),
          name: 'Push day',
          exercises: [
            WorkoutExercise(
              exerciseId: 'press',
              sets: [
                _set(SetType.warmup, 0, 40, 10),
                _set(SetType.working, 0, 80, 8, rir: 2),
                _set(SetType.working, 1, 82.5, 6),
              ],
            ),
          ],
        ),
      ]),
    );
    // Logged now, in the workout in progress: not history.
    await h.logSet('working-0', load: '90', count: '5');

    await h.openMenuOf('Bench press', 'History');
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Push day'), findsOneWidget);
    expect(_inSheet('40 kg × 10'), findsOneWidget);
    expect(_inSheet('80 kg × 8'), findsOneWidget);
    expect(_inSheet('82.5 kg × 6'), findsOneWidget);
    expect(_inSheet('90 kg × 5'), findsNothing);
    expect(_inSheet('RIR 2'), findsOneWidget);
    // A glance only: a tap does not leave the workout.
    await h.tap(find.text('Push day'));
    expect(find.text('Push day'), findsOneWidget);

    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.text('History'), findsNothing);
    expect(h.card('Bench press'), findsOneWidget);
  });

  testWidgets('a step on a list of the lifter\'s own shows as that step', (
    tester,
  ) async {
    final h = WorkoutHarness(tester);
    await h.open(
      prefs: _noTimer,
      seed: (_) => WorkoutRepository(h.db).saveAll([
        Workout(
          id: 'banded',
          startedAt: DateTime.utc(2026, 11, 22, 9),
          completedAt: DateTime.utc(2026, 11, 22, 10),
          exercises: [
            WorkoutExercise(
              exerciseId: 'press',
              sets: [
                LoggedSet(
                  type: SetType.working,
                  index: 0,
                  weightText: 'Red band',
                  reps: 12,
                  loggedAt: DateTime.utc(2026, 11, 22, 9),
                ),
              ],
            ),
          ],
        ),
      ]),
    );
    await h.openMenuOf('Bench press', 'History');
    expect(_inSheet('Red band × 12'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.textContaining('kg'),
      ),
      findsNothing,
    );
  });

  testWidgets('an exercise never trained says so', (tester) async {
    final h = WorkoutHarness(tester);
    await h.open(prefs: _noTimer);
    await h.openMenuOf('Bench press', 'History');
    expect(find.text('Not trained yet'), findsOneWidget);
  });
}
