import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/app/routes.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/exercise_repository.dart';
import 'package:soretoday/data/routine_repository.dart';
import 'package:soretoday/domain/model/exercise.dart';
import 'package:soretoday/domain/model/planned_set.dart';
import 'package:soretoday/domain/model/routine.dart';
import 'package:soretoday/domain/model/slot.dart';
import 'package:soretoday/domain/plan/edit/slot_edit.dart';
import 'package:soretoday/features/program/editor/superset_card.dart';

import '../../../support/app_harness.dart';
import '../../../support/test_database.dart';
import '../../reorder/reorder_harness.dart';

const _set = PlannedSet(restSeconds: 60);

Slot _slot(String id, {String? superset}) => Slot(
  id: id,
  exerciseId: id,
  sets: const [_set, _set],
  supersetGroup: superset,
);

/// A routine with a superset of three exercises between two on their own.
const _names = {
  'a': 'Squat',
  'b': 'Bench press',
  'c': 'Cable row',
  'd': 'Lateral raise',
  'e': 'Plank',
};

/// A superset is one card in the editor: it moves whole, its exercises are
/// edited round by round in one place, and it can be undone.
void main() {
  late AppDatabase db;

  setUp(() async {
    db = testDatabase();
    await ExerciseRepository(db).saveAll([
      for (final MapEntry(:key, :value) in _names.entries)
        Exercise(id: key, name: value),
    ]);
    await RoutineRepository(db).save(
      Routine(
        id: 'r',
        name: 'Full body',
        slots: [
          _slot('a'),
          _slot('b', superset: 'A'),
          _slot('c', superset: 'A'),
          _slot('d', superset: 'A'),
          _slot('e'),
        ],
      ),
      at: testNow,
    );
  });
  tearDown(() => db.close());

  Future<void> open(WidgetTester tester) async {
    await pumpApp(tester, db);
    // A tall phone: every exercise shows under the routine's name and note.
    tester.view.physicalSize = const Size(1206, 3600);
    await push(tester, routineEditorRoute('r'));
  }

  Finder inCard(String text) =>
      find.descendant(of: find.byType(SupersetCard), matching: find.text(text));

  Future<Routine> saved(WidgetTester tester) async {
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    return (await RoutineRepository(db).find('r'))!;
  }

  Future<void> cardMenu(WidgetTester tester, String action) async {
    await tester.tap(find.byTooltip('Superset options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(action));
    await tester.pumpAndSettle();
  }

  testWidgets('three exercises of a superset sit in one card', (tester) async {
    await open(tester);
    expect(find.byType(SupersetCard), findsOneWidget);
    expect(inCard('Superset'), findsOneWidget);
    expect(inCard('2 rounds · rest 1 min after each round'), findsOneWidget);
    for (final name in ['Bench press', 'Cable row', 'Lateral raise']) {
      expect(inCard(name), findsOneWidget);
    }
    expect(inCard('Squat'), findsNothing);
    expect(find.text('Superset A'), findsNothing);
    expect(shownOrder(tester, _names.values), [
      'Squat',
      'Bench press',
      'Cable row',
      'Lateral raise',
      'Plank',
    ]);
  });

  testWidgets('the card drags as one, over the exercise above it', (
    tester,
  ) async {
    await open(tester);
    final head = find.descendant(
      of: find.byKey(const Key('superset_head_b')),
      matching: find.byIcon(Icons.drag_indicator_rounded),
    );
    final gesture = await tester.startGesture(
      tester.getCenter(head),
      kind: PointerDeviceKind.touch,
    );
    // Held, the card folds to one line, so it moves like any row.
    await tester.pump(const Duration(milliseconds: 16));
    expect(inCard('Bench press · Cable row · Lateral raise'), findsOneWidget);
    for (var i = 0; i < 12; i++) {
      await gesture.moveBy(const Offset(0, -20));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await gesture.up();
    await tester.pumpAndSettle();
    expect(shownOrder(tester, _names.values), [
      'Bench press',
      'Cable row',
      'Lateral raise',
      'Squat',
      'Plank',
    ]);
    final routine = await saved(tester);
    expect([for (final s in routine.slots) s.id], ['b', 'c', 'd', 'a', 'e']);
    expect(
      [for (final s in routine.slots) s.supersetGroup],
      ['A', 'A', 'A', null, null],
    );
  });

  testWidgets('an exercise is put in order inside the card', (tester) async {
    await open(tester);
    final pitch = rowPitch(tester, 'Bench press', 'Cable row');
    await dragByHandle(tester, 'Bench press', pitch * 2);
    expect(shownOrder(tester, _names.values), [
      'Squat',
      'Cable row',
      'Lateral raise',
      'Bench press',
      'Plank',
    ]);
    expect(find.byType(SupersetCard), findsOneWidget);
  });

  testWidgets('Edit sets edits the rounds of every exercise at once', (
    tester,
  ) async {
    await open(tester);
    await cardMenu(tester, 'Edit sets');
    expect(find.text('Round 1'), findsOneWidget);
    expect(find.text('Round 2'), findsOneWidget);
    // Round by round, one set of each exercise.
    expect(find.text('Bench press'), findsWidgets);

    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('superset_rounds')),
        matching: find.byTooltip('More'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Round 3'), findsOneWidget);

    await tester.tap(find.byKey(const Key('superset_rest')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1:30 min').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(inCard('3 rounds · rest 1:30 min after each round'), findsOneWidget);

    final routine = await saved(tester);
    for (final slot in routine.slots.skip(1).take(3)) {
      expect(SlotSets.of(slot).working, hasLength(3));
      expect(slot.supersetRestSeconds, 90);
      expect(SlotSets.of(slot).working.map((s) => s.restSeconds), [90, 90, 90]);
    }
    expect(SlotSets.of(routine.slots.first).working, hasLength(2));
  });

  testWidgets('Unlink makes separate rows again', (tester) async {
    await open(tester);
    await cardMenu(tester, 'Unlink');
    expect(find.byType(SupersetCard), findsNothing);
    final routine = await saved(tester);
    expect(routine.slots.map((s) => s.supersetGroup), everyElement(isNull));
  });

  testWidgets('one exercise leaves the superset, the rest stays one', (
    tester,
  ) async {
    await open(tester);
    final menu = find.descendant(
      of: find.ancestor(of: inCard('Cable row'), matching: find.byType(Row)),
      matching: find.byTooltip('Exercise options'),
    );
    await tester.tap(menu.first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Take out of the superset'));
    await tester.pumpAndSettle();
    expect(inCard('Cable row'), findsNothing);
    expect(inCard('Bench press'), findsOneWidget);
    expect(shownOrder(tester, _names.values), [
      'Squat',
      'Bench press',
      'Lateral raise',
      'Cable row',
      'Plank',
    ]);
  });

  testWidgets('Remove takes the whole superset out', (tester) async {
    await open(tester);
    await cardMenu(tester, 'Remove superset');
    expect(find.byType(SupersetCard), findsNothing);
    expect(find.text('Superset removed.'), findsOneWidget);
    final routine = await saved(tester);
    expect([for (final s in routine.slots) s.id], ['a', 'e']);
  });
}
