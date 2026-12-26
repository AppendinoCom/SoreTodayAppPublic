import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/features/workout/exercise_card.dart';
import 'package:soretoday/features/workout/exercise_card_header.dart';
import 'package:soretoday/features/workout/rest/rest_timer_view.dart';

import '../../support/duo.dart';
import 'workout_harness.dart';

/// A workout in the three windows of iPhone Duo.
void main() {
  final list = find.byKey(const ValueKey('workout_exercise_list'));

  for (final posture in Posture.values) {
    testWidgets('${posture.name}: the rest stands in the middle of the '
        'window', (tester) async {
      final app = WorkoutHarness(tester);
      await app.open();
      await fold(tester, posture);
      await tester.enterText(app.fieldOf('working-0', 0), '80');
      await tester.enterText(app.fieldOf('working-0', 1), '8');
      await app.tap(app.tickOf('working-0'));

      final card = tester.getRect(find.byKey(const ValueKey('rest_card')));
      expect(card.center.dx, posture.size.width / 2);
      expect(card.width, lessThanOrEqualTo(440));
      expect(find.byType(RestTimerBar), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('the exercises go on beside a rest narrower than the window', (
    tester,
  ) async {
    final app = WorkoutHarness(tester);
    await app.open();
    await fold(tester, Posture.openLying);
    await tester.enterText(app.fieldOf('working-0', 0), '80');
    await tester.enterText(app.fieldOf('working-0', 1), '8');
    await app.tap(app.tickOf('working-0'));

    final scroll = find.ancestor(
      of: list,
      matching: find.byType(SingleChildScrollView),
    );
    expect(tester.getRect(scroll).bottom, Posture.openLying.size.height);
    // The last button still comes clear of the rest.
    final finish = find.text('Finish workout');
    await tester.drag(scroll, const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(
      tester.getRect(finish).bottom,
      lessThan(tester.getRect(find.byKey(const ValueKey('rest_card'))).top),
    );
  });

  testWidgets('on a wide window the exercise picked in the list opens '
      'beside it', (tester) async {
    final app = WorkoutHarness(tester);
    await app.open();
    await fold(tester, Posture.openLying);

    expect(list, findsOneWidget);
    expect(tester.getRect(list).right, lessThan(951 / 2));
    expect(find.byType(ExerciseCard), findsOneWidget);
    expect(app.card('Bench press'), findsOneWidget);

    await app.tap(find.descendant(of: list, matching: find.text('Cable fly')));
    expect(app.card('Cable fly'), findsOneWidget);
    expect(app.card('Bench press'), findsNothing);
    expect(tester.getRect(app.card('Cable fly')).left, greaterThan(951 / 2));

    // The pane never empties: its header does not close the exercise.
    final header = tester.getRect(find.byType(ExerciseCardHeader).last);
    await tester.tapAt(header.centerRight - const Offset(70, 0));
    await tester.pumpAndSettle();
    expect(app.row('working-0'), findsOneWidget);
  });

  testWidgets('on a tall window closed exercises pair up and last time has '
      'a column', (tester) async {
    final app = WorkoutHarness(tester);
    await app.open(free: ['press', 'fly', 'curl', 'plank']);
    await fold(tester, Posture.openUpright);

    expect(find.text('LAST TIME'), findsOneWidget);
    final open = tester.getRect(app.card('Bench press'));
    final fly = tester.getRect(app.card('Cable fly'));
    final curl = tester.getRect(app.card('Curl'));
    expect(open.width, greaterThan(600));
    expect(fly.top, curl.top);
    expect(fly.right, lessThan(curl.left));
  });

  testWidgets('a value typed but not ticked survives folding', (tester) async {
    final app = WorkoutHarness(tester);
    await app.open();
    await fold(tester, Posture.closed);
    await tester.enterText(app.fieldOf('working-0', 0), '82.5');
    await tester.pumpAndSettle();

    for (final posture in [
      Posture.openLying,
      Posture.openUpright,
      Posture.closed,
    ]) {
      await fold(tester, posture);
      expect(find.text('82.5'), findsOneWidget, reason: posture.name);
    }
  });
}
