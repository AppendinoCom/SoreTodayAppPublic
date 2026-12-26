import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/workout_repository.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/wellness/readiness_answer.dart';
import 'package:soretoday/domain/wellness/workout_readiness.dart';

import '../../support/free_app.dart';
import '../../support/test_database.dart';
import '../../support/training_app.dart';
import 'smart_readiness_harness.dart';

String _textOf(WidgetTester tester, Key key) {
  final widget = tester.widget<Text>(find.byKey(key));
  return widget.data ?? widget.textSpan!.toPlainText();
}

/// The answer's notice (with its own *Undo*) lies over the top of the
/// screen for a few seconds; let it go before tapping under it.
Future<void> _noticeGone(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 10));
  await tester.pumpAndSettle();
}

Future<Workout> _open(AppDatabase db) async {
  final repository = WorkoutRepository(db);
  final id = await repository.latestOpenWorkoutId(
    since: trainingNow.subtract(const Duration(hours: 12)),
  );
  return (await repository.find(id!))!;
}

/// The Smart workout on a Readiness day (READINESS_PLAN.md §11.6,
/// §11.13 slice 5): the *Coming up* line with **Change**, the day's offer
/// on the Smart screen, the struck set counts and a started workout that
/// is cut once.
void main() {
  late AppDatabase db;

  setUp(() async {
    db = testDatabase();
    await seedSmartDay(db);
  });
  tearDown(() => db.close());

  testWidgets('the offer shows on the Smart screen without Move it when '
      'nothing is planned; no line before an answer', (tester) async {
    await lowDay(db);
    await openSmart(tester, db);
    expect(find.byKey(const ValueKey('low_day_offer')), findsOneWidget);
    expect(find.byKey(const ValueKey('low_day_lighter')), findsOneWidget);
    expect(find.byKey(const ValueKey('low_day_asPlanned')), findsOneWidget);
    expect(find.byKey(const ValueKey('low_day_move')), findsNothing);
    expect(find.byKey(const ValueKey('gen_readiness_line')), findsNothing);
  });

  testWidgets('Go lighter: the line, the struck counts, and Change brings '
      'the offer back', (tester) async {
    await lowDay(db);
    await openSmart(tester, db);
    await tapOn(tester, find.byKey(const ValueKey('low_day_lighter')));
    final workout = smartShown(tester).workout;
    final score = workout.readiness.adjustment.score;

    expect(find.byKey(const ValueKey('low_day_offer')), findsNothing);
    expect(
      _textOf(tester, const ValueKey('gen_readiness_text')),
      startsWith('Readiness $score: fewer sets, no added weight'),
    );
    expect(_textOf(tester, const Key('gen_summary')), contains('(was '));
    final cut = [
      for (var i = 0; i < workout.picks.length; i++)
        if (workout.cutAt(i) > 0) i,
    ];
    expect(cut, isNotEmpty);
    final first = cut.first;
    final line = _textOf(tester, Key('gen_sets_$first'));
    final counts = RegExp(r'^(\d+) × (\d+) × ').firstMatch(line)!;
    expect(int.parse(counts[1]!), int.parse(counts[2]!) + workout.cutAt(first));

    await _noticeGone(tester);
    await tapOn(tester, find.byKey(const ValueKey('gen_readiness_change')));
    expect(await todaysAnswer(db), isNull);
    expect(find.byKey(const ValueKey('low_day_offer')), findsOneWidget);
    expect(find.byKey(const ValueKey('gen_readiness_line')), findsNothing);
    expect(
      smartShown(tester).workout.readiness.adjustment.level,
      ReadinessEase.none,
    );
  });

  testWidgets('Keep weights: the line says so and no set count changes', (
    tester,
  ) async {
    await holdDay(db);
    await openSmart(tester, db);
    await tapOn(tester, find.byKey(const ValueKey('low_day_hold')));
    final workout = smartShown(tester).workout;
    expect(
      _textOf(tester, const ValueKey('gen_readiness_text')),
      'Readiness ${workout.readiness.adjustment.score}: '
      'same weights as last time',
    );
    expect(workout.workSets, workout.uncutWorkSets);
    expect(_textOf(tester, const Key('gen_summary')), isNot(contains('(was')));
  });

  testWidgets('a started lighter Smart workout is cut once and Undo puts '
      'the generated sets back', (tester) async {
    await lowDay(db);
    await openSmart(tester, db);
    await tapOn(tester, find.byKey(const ValueKey('low_day_lighter')));
    final shown = smartShown(tester).workout;
    await tapOn(tester, find.byKey(const Key('gen_start')));

    var workout = await _open(db);
    final mark = workout.readiness!;
    expect(mark.level, ReadinessEase.lighter);
    var working = 0;
    for (final slot in workout.plan!.slots) {
      working += slot.sets.where((s) => s.type == SetType.working).length;
    }
    var removed = 0;
    for (final exercise in workout.exercises) {
      removed += exercise.removedSets[SetType.working]?.length ?? 0;
    }
    // Every generated set is in the workout and the cut ones are taken
    // out once, as the Smart screen showed them.
    expect(working, shown.uncutWorkSets);
    expect(removed, shown.uncutWorkSets - shown.workSets);
    expect((await todaysAnswer(db))!.applied, isTrue);

    await _noticeGone(tester);
    await tapOn(tester, find.byKey(const ValueKey('readiness_banner_undo')));
    workout = await _open(db);
    expect(workout.readiness, isNull);
    for (final exercise in workout.exercises) {
      expect(exercise.removedSets, isEmpty);
    }
    expect((await todaysAnswer(db))!.choice, ReadinessChoice.asPlanned);
  });
}
