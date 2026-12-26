import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/app/routes.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/domain/gym/equipment_catalogue.dart';
import 'package:soretoday/features/gyms/gym_editor_logic.dart';
import 'package:soretoday/features/gyms/gym_editor_screen.dart';

import '../../support/fitbod_app.dart';
import '../../support/test_database.dart';
import '../../support/training_app.dart';

void main() {
  group('the summary of a gym draft', () {
    test('groups the ticked items by category in catalogue order', () {
      final draft = const GymDraft()
          .toggled(GymItem.treadmill)
          .toggled(GymItem.barbell)
          .toggled(GymItem.dumbbell);
      expect(draft.selectedByCategory, {
        EquipmentCategory.freeWeights: [
          catalogueItem(GymItem.dumbbell),
          catalogueItem(GymItem.barbell),
        ],
        EquipmentCategory.cardio: [catalogueItem(GymItem.treadmill)],
      });
    });

    test('folds to two items of every category and unfolds to all', () {
      final few = const GymDraft()
          .toggled(GymItem.treadmill)
          .toggled(GymItem.barbell)
          .toggled(GymItem.dumbbell)
          .selectedByCategory;
      expect(summaryShown(few, expanded: false), same(few));

      final all = const GymDraft()
          .withCategory(EquipmentCategory.freeWeights, on: true)
          .withCategory(EquipmentCategory.cardio, on: true)
          .selectedByCategory;
      final folded = summaryShown(all, expanded: false);
      expect(folded.keys, all.keys);
      for (final items in folded.values) {
        expect(items, hasLength(summaryFoldedPerCategory));
      }
      expect(summaryShown(all, expanded: true), same(all));
    });
  });

  group('the summary on Edit gym', () {
    late AppDatabase db;

    setUp(() async {
      db = testDatabase();
      await seedTraining(db);
      await seedGyms(db, [homeGym, bigGym], active: homeGym);
    });
    tearDown(() => db.close());

    Future<void> open(WidgetTester tester, String id) async {
      await pumpFitbodApp(tester, db);
      await pushRoute(tester, gymsRoute);
      await tester.tap(find.byKey(Key('gym_$id')));
      await tester.pumpAndSettle();
      expect(find.byType(GymEditorScreen), findsOneWidget);
    }

    Future<void> tapShown(WidgetTester tester, Finder target) async {
      await Scrollable.ensureVisible(tester.element(target), alignment: 0.5);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    Finder inSummary(String text) => find.descendant(
      of: find.byKey(const Key('gym_summary')),
      matching: find.text(text),
    );

    testWidgets('follows the tiles as they are ticked', (tester) async {
      await open(tester, 'home');
      expect(find.text('3 selected'), findsOneWidget);
      expect(inSummary('Dumbbells'), findsOneWidget);
      expect(inSummary('Treadmill'), findsNothing);

      await tapShown(tester, find.byKey(const Key('gym_group_cardio')));
      expect(find.text('15 selected'), findsOneWidget);
      expect(inSummary('Cardio'), findsOneWidget);
      // Fifteen are folded to two of each category.
      expect(inSummary('Treadmill'), findsOneWidget);
      expect(inSummary('Swimming pool'), findsNothing);
      expect(inSummary('+10 more'), findsOneWidget);
      expect(find.text('Show all 15'), findsOneWidget);
      await closeApp(tester);
    });

    testWidgets('a long summary unfolds, folds, and shows an item', (
      tester,
    ) async {
      await open(tester, 'big');
      await tapShown(tester, find.byKey(const Key('gym_group_cardio')));
      await Scrollable.ensureVisible(
        tester.element(find.byKey(const Key('gym_summary'))),
      );
      await tester.pumpAndSettle();
      final toggle = find.byKey(const Key('gym_summary_toggle'));
      expect(toggle, findsOneWidget);
      final folded = tester.getSize(find.byKey(const Key('gym_summary')));
      await tapShown(tester, toggle);
      expect(find.text('Show less'), findsOneWidget);
      final unfolded = tester.getSize(find.byKey(const Key('gym_summary')));
      expect(unfolded.height, greaterThan(folded.height));

      final last = find.byKey(const Key('gym_summary_treadmill'));
      final tile = find.byKey(const Key('gym_equipment_treadmill'));
      final screen = tester.getSize(find.byType(GymEditorScreen));
      await Scrollable.ensureVisible(tester.element(last), alignment: 0.5);
      await tester.pumpAndSettle();
      expect(tester.getCenter(tile).dy, greaterThan(screen.height));
      await tester.tap(last);
      await tester.pumpAndSettle();
      final y = tester.getCenter(tile).dy;
      expect(y, inExclusiveRange(0, screen.height));
      await closeApp(tester);
    });

    testWidgets('the rowing ergometer and the row machine are told apart', (
      tester,
    ) async {
      await open(tester, 'home');
      for (final (id, name) in [
        (GymItem.rowingMachine, 'Rowing machine'),
        (GymItem.rowMachine, 'Chest-supported row machine'),
      ]) {
        final tile = find.byKey(Key('gym_equipment_$id'));
        await Scrollable.ensureVisible(tester.element(tile));
        await tester.pumpAndSettle();
        expect(
          find.descendant(of: tile, matching: find.text(name)),
          findsOneWidget,
        );
      }
      await closeApp(tester);
    });

    testWidgets('an empty gym shows a hint', (tester) async {
      await pumpFitbodApp(tester, db);
      await pushRoute(tester, gymEditorRoute());
      expect(find.byKey(const Key('gym_summary_empty')), findsOneWidget);
      expect(find.text('None selected'), findsOneWidget);
      await closeApp(tester);
    });
  });
}
