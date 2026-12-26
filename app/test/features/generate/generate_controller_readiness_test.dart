import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/domain/settings/wellness_prefs.dart';
import 'package:soretoday/domain/wellness/readiness_answer.dart';
import 'package:soretoday/domain/wellness/workout_readiness.dart';
import 'package:soretoday/features/wellness/readiness/readiness_actions.dart';

import '../../support/free_app.dart';
import '../../support/test_database.dart';
import '../wellness/readiness_harness.dart';
import 'smart_readiness_harness.dart';

/// The Smart workout's controller and the day's Readiness answer
/// (READINESS_PLAN.md §11.6, §11.13 slice 5): the answer is part of the
/// proposal's cache key, and one given on the Smart screen is the day's.
void main() {
  late AppDatabase db;

  setUp(() async {
    db = testDatabase();
    await seedSmartDay(db);
  });
  tearDown(() => db.close());

  testWidgets('an answer on the Smart screen is the day\'s answer and '
      'makes the proposal anew', (tester) async {
    await lowDay(db);
    await openSmart(tester, db);
    final before = smartShown(tester).workout;
    expect(before.readiness.adjustment.level, ReadinessEase.none);

    await tapOn(tester, find.byKey(const ValueKey('low_day_lighter')));
    final answer = (await todaysAnswer(db))!;
    expect(answer.choice, ReadinessChoice.lighter);
    expect(answer.cardioOnly, isFalse);

    final after = smartShown(tester).workout;
    expect(after.readiness.adjustment.level, ReadinessEase.lighter);
    expect(after.readiness.adjustment.score, answer.score);
    expect(after.workSets, lessThan(before.workSets));
    expect(after.uncutWorkSets, before.workSets);
    expect(
      [for (final p in after.picks) p.exercise.id],
      [for (final p in before.picks) p.exercise.id],
    );
  });

  testWidgets('an answer given on Today reaches the proposal; forgetting it '
      'brings the ordinary one back', (tester) async {
    await holdDay(db);
    await openSmart(tester, db);
    final container = smartContainer(tester);
    final usual = smartShown(tester).workout;

    await container.read(readinessActionsProvider).answer(ReadinessChoice.hold);
    await tester.pumpAndSettle();
    final held = smartShown(tester).workout;
    expect(held.readiness.adjustment.level, ReadinessEase.hold);
    expect(held.workSets, usual.workSets);

    await container.read(readinessActionsProvider).answer(null);
    await tester.pumpAndSettle();
    expect(
      smartShown(tester).workout.readiness.adjustment.level,
      ReadinessEase.none,
    );
  });

  testWidgets('with adjusting off the answer changes nothing', (tester) async {
    await lowDay(db);
    await setPrefs(db, {WellnessPrefs.keyReadinessAdjusts: false});
    await openSmart(tester, db);
    expect(find.byKey(const ValueKey('low_day_offer')), findsNothing);
    await smartContainer(tester)
        .read(readinessActionsProvider)
        .answer(ReadinessChoice.lighter);
    await tester.pumpAndSettle();
    expect(
      smartShown(tester).workout.readiness.adjustment.level,
      ReadinessEase.none,
    );
    expect(find.byKey(const ValueKey('gen_readiness_line')), findsNothing);
  });
}
