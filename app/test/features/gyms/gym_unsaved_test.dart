import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/app/routes.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/gym_repository.dart';
import 'package:soretoday/domain/gym/equipment_catalogue.dart';
import 'package:soretoday/domain/gym/gym.dart';
import 'package:soretoday/features/gyms/gym_editor_logic.dart';
import 'package:soretoday/features/gyms/gym_editor_screen.dart';
import 'package:soretoday/features/gyms/gyms_screen.dart';
import 'package:soretoday/features/common/unsaved_changes.dart';

import '../../support/fitbod_app.dart';
import '../../support/test_database.dart';
import '../../support/training_app.dart';

void main() {
  group('a gym draft against the saved gym', () {
    const gym = Gym(
      id: 'g',
      name: 'Home',
      equipment: {GymItem.dumbbell},
      note: 'Basement',
    );

    test('is unchanged as loaded, and again once a change is undone', () {
      final draft = GymDraft.of(gym);
      expect(draft.differsFrom(gym, name: 'Home', note: 'Basement'), isFalse);
      final back = draft.toggled(GymItem.treadmill).toggled(GymItem.treadmill);
      expect(back.differsFrom(gym, name: ' Home ', note: 'Basement'), isFalse);
    });

    test('is changed by an item, the weights, the name or the note', () {
      final draft = GymDraft.of(gym);
      bool differs(
        GymDraft d, {
        String name = 'Home',
        String note = 'Basement',
      }) => d.differsFrom(gym, name: name, note: note);
      expect(differs(draft.toggled(GymItem.treadmill)), isTrue);
      expect(
        differs(
          draft.copyWith(weights: const GymWeights(stack: WeightStack())),
        ),
        isTrue,
      );
      expect(differs(draft, name: 'Garage'), isTrue);
      expect(differs(draft, note: ''), isTrue);
    });

    test('a new gym is changed once anything is in it', () {
      const empty = GymDraft();
      expect(empty.differsFrom(null, name: '  ', note: ''), isFalse);
      expect(empty.differsFrom(null, name: 'Garage', note: ''), isTrue);
      expect(
        empty.toggled(GymItem.barbell).differsFrom(null, name: '', note: ''),
        isTrue,
      );
    });
  });

  group('leaving the gym editor', () {
    late AppDatabase db;

    setUp(() async {
      db = testDatabase();
      await seedTraining(db);
      await seedGyms(db, [homeGym], active: homeGym);
    });
    tearDown(() => db.close());

    Future<void> openHome(WidgetTester tester) async {
      await pumpFitbodApp(tester, db);
      await pushRoute(tester, gymsRoute);
      await tester.tap(find.byKey(const Key('gym_home')));
      await tester.pumpAndSettle();
      expect(find.byType(GymEditorScreen), findsOneWidget);
    }

    Future<void> toggle(WidgetTester tester, String id) async {
      final tile = find.byKey(Key('gym_equipment_$id'));
      await tester.scrollUntilVisible(
        tile,
        200,
        scrollable: find
            .descendant(
              of: find.byType(GymEditorScreen),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await Scrollable.ensureVisible(tester.element(tile), alignment: 0.5);
      await tester.pumpAndSettle();
      await tester.tap(tile);
      await tester.pumpAndSettle();
    }

    /// Android's back, the same pop the iOS back swipe asks for.
    Future<void> goBack(WidgetTester tester) async {
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
    }

    Finder answer(UnsavedChoice value) =>
        find.byKey(ValueKey('action_sheet_$value'));

    testWidgets('nothing changed, or a change undone, leaves without asking', (
      tester,
    ) async {
      await openHome(tester);
      await goBack(tester);
      expect(find.byType(GymEditorScreen), findsNothing);
      expect(find.byType(GymsScreen), findsOneWidget);

      await tester.tap(find.byKey(const Key('gym_home')));
      await tester.pumpAndSettle();
      await toggle(tester, GymItem.treadmill);
      await toggle(tester, GymItem.treadmill);
      await goBack(tester);
      expect(find.text('Save your changes?'), findsNothing);
      expect(find.byType(GymEditorScreen), findsNothing);
      await closeApp(tester);
    });

    testWidgets('a change asks; keep editing stays, discard drops it', (
      tester,
    ) async {
      await openHome(tester);
      await toggle(tester, GymItem.treadmill);
      await goBack(tester);
      expect(find.text('Save your changes?'), findsOneWidget);

      await tester.tap(answer(UnsavedChoice.keepEditing));
      await tester.pumpAndSettle();
      expect(find.byType(GymEditorScreen), findsOneWidget);
      expect(find.text('Save your changes?'), findsNothing);

      await goBack(tester);
      await tester.tap(answer(UnsavedChoice.discard));
      await tester.pumpAndSettle();
      expect(find.byType(GymEditorScreen), findsNothing);
      final gyms = await GymRepository(db).all();
      expect(gyms.single.has(GymItem.treadmill), isFalse);
      await closeApp(tester);
    });

    testWidgets('save from the question keeps the change and leaves', (
      tester,
    ) async {
      await openHome(tester);
      await tester.enterText(find.byKey(const Key('gym_name')), 'Garage');
      await tester.pumpAndSettle();
      await goBack(tester);
      await tester.tap(answer(UnsavedChoice.save));
      await tester.pumpAndSettle();
      expect(find.byType(GymEditorScreen), findsNothing);
      final gyms = await GymRepository(db).all();
      expect(gyms.single.name, 'Garage');
      await closeApp(tester);
    });
  });
}
