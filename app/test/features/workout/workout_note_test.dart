import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/domain/model/program.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';

import 'workout_harness.dart';

void main() {
  testWidgets('a note on the whole workout is written, kept and taken off', (
    tester,
  ) async {
    final h = WorkoutHarness(tester);
    await h.open(prefs: {AppPrefs.keyTimerEnabled: false});

    expect(find.text('Add a note on this workout'), findsOneWidget);
    await h.tap(find.byKey(const ValueKey('workout_note')));
    expect(find.text('Workout note'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, '  Left knee fine  ');
    await h.tap(find.byKey(const ValueKey('workout_note_save')));

    expect(find.text('Left knee fine'), findsOneWidget);
    expect((await h.workouts.find(h.workoutId))?.note, 'Left knee fine');

    await h.tap(find.byKey(const ValueKey('workout_note')));
    await tester.enterText(find.byType(TextField).last, ' ');
    await h.tap(find.byKey(const ValueKey('workout_note_save')));
    expect(find.text('Add a note on this workout'), findsOneWidget);
    expect((await h.workouts.find(h.workoutId))?.note, isNull);
  });

  testWidgets('the note of the day the workout is trained by shows on top', (
    tester,
  ) async {
    final program = Program.fromJson({
      'id': 'p',
      'name': 'Press',
      'exercises': [
        {
          'id': 'press',
          'name': 'Overhead Press',
          'equipment': ['barbell'],
        },
      ],
      'days': [
        {
          'id': 'd1',
          'name': 'Press day',
          'note': 'Brace before each rep',
          'slots': [
            {
              'id': 's.press',
              'exercise': 'press',
              'sets': [
                {'reps': '5'},
              ],
            },
          ],
        },
      ],
      'weeks': [<String, Object?>{}],
    });
    final h = WorkoutHarness(tester, program: program);
    await h.open(prefs: {AppPrefs.keyTimerEnabled: false});
    expect(find.byKey(const ValueKey('plan_note')), findsOneWidget);
    expect(find.textContaining('Brace before each rep'), findsOneWidget);
  });

  test('a routine keeps its note through JSON, and a blank one is none', () {
    const routine = Routine(id: 'r', name: 'Push', note: 'Elbows in');
    expect(Routine.fromJson(routine.toJson()).note, 'Elbows in');
    expect(routine.withNote('  ').note, isNull);
    expect(routine.copyWith(name: 'Push A').note, 'Elbows in');
    expect(
      Routine.fromJson({'id': 'r', 'name': 'x', 'note': ' '}).note,
      isNull,
    );
  });
}
