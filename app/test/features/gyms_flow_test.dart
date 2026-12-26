import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/app/routes.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/gym_repository.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/domain/gym/equipment_catalogue.dart';
import 'package:soretoday/domain/gym/gym.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/features/gyms/gym_editor_screen.dart';
import 'package:soretoday/features/gyms/gyms_screen.dart';
import 'package:soretoday/features/settings/settings_screen.dart';

import '../support/fitbod_app.dart';
import '../support/test_database.dart';
import '../support/training_app.dart';
import '../support/under_bars.dart';

void main() {
  late AppDatabase db;

  setUp(() async {
    db = testDatabase();
    await seedTraining(db);
  });
  tearDown(() => db.close());

  Future<List<Gym>> savedGyms() => GymRepository(db).all();
  Future<String?> activeGymId() async =>
      AppPrefs.fromMap(await SettingsRepository(db).all()).activeGymId;

  Future<void> tapKey(WidgetTester tester, String key) async {
    final target = find.byKey(Key(key));
    // Into the middle of the screen, so that the top of a form stays.
    await Scrollable.ensureVisible(tester.element(target), alignment: 0.5);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  /// Scrolls the Settings tab down to the row of the gyms.
  Future<void> showGymTile(WidgetTester tester) async {
    await scrollClear(
      tester,
      find.byKey(const Key('settings_gyms')),
      200,
      scrollable: find
          .descendant(
            of: find.byType(SettingsScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle();
  }

  /// Scrolls the editor down to [key], or up with [up].
  Future<void> scrollTo(WidgetTester tester, String key, {bool up = false}) =>
      scrollClear(
        tester,
        find.byKey(Key(key)),
        up ? -200 : 200,
        scrollable: find
            .descendant(
              of: find.byType(GymEditorScreen),
              matching: find.byType(Scrollable),
            )
            .first,
      );

  testWidgets('a home gym is made from a preset, with cardio and dumbbells', (
    tester,
  ) async {
    await pumpFitbodApp(tester, db);
    await openTab(tester, 'Profile');
    await showGymTile(tester);
    expect(find.text('No gym set: every exercise is offered'), findsOneWidget);
    await tapKey(tester, 'settings_gyms');
    expect(find.byType(GymsScreen), findsOneWidget);
    expect(find.text('No gym yet'), findsOneWidget);

    await tapKey(tester, 'gym_add');
    expect(find.byType(GymEditorScreen), findsOneWidget);
    await tapKey(tester, 'gym_preset_home');
    expect(find.widgetWithText(TextField, 'Home gym'), findsOneWidget);
    expect(find.text('Free weights  1 of 16'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('gym_name')), 'Garage');
    // The bar taken away, a treadmill and a rower on top of the preset.
    await scrollTo(tester, 'gym_equipment_pull-up-bar');
    await tapKey(tester, 'gym_equipment_pull-up-bar');
    await scrollTo(tester, 'gym_equipment_treadmill');
    await tapKey(tester, 'gym_equipment_treadmill');
    await tapKey(tester, 'gym_equipment_rowing-machine');
    // Running outside is no gym's equipment: it is not listed.
    expect(
      find.byKey(const Key('gym_equipment_outdoor-running')),
      findsNothing,
    );

    // The dumbbells they own: the usual set without the 50s.
    await scrollTo(tester, 'gym_weights_dumbbells');
    await tapKey(tester, 'gym_weights_dumbbells');
    await revealClear(
      tester,
      find.byKey(const Key('gym_weight_dumbbells_50.0')),
    );
    await tester.pumpAndSettle();
    // A chip says its unit, not a bare number.
    expect(
      find.descendant(
        of: find.byKey(const Key('gym_weight_dumbbells_50.0')),
        matching: find.text('50 kg'),
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('gym_weight_dumbbells_50.0')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('gym_weights_done')));
    await tester.pumpAndSettle();

    await scrollTo(tester, 'gym_note');
    await tester.enterText(find.byKey(const Key('gym_note')), 'Cold in winter');
    await tapKey(tester, 'gym_save');

    expect(find.byType(GymsScreen), findsOneWidget);
    expect(find.text('Garage'), findsOneWidget);
    expect(find.text('9 pieces of equipment'), findsOneWidget);
    expect(find.text('Training here'), findsOneWidget);
    final gym = (await savedGyms()).single;
    expect((gym.name, gym.note), ('Garage', 'Cold in winter'));
    expect(
      gym.equipment,
      {...GymPreset.home.equipment, GymItem.treadmill, GymItem.rowingMachine}
        ..remove(GymItem.pullUpBar),
    );
    expect(gym.weights.dumbbells, [
      for (final kg in GymWeights.usualDumbbells)
        if (kg != 50) kg,
    ]);
    expect(await activeGymId(), gym.id);

    // Back in Settings the gym is named.
    await tester.pageBack();
    await tester.pumpAndSettle();
    await showGymTile(tester);
    expect(find.text('Garage'), findsOneWidget);
    expect(find.text('9 pieces of equipment'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('a gym is edited, a category ticked, searched', (tester) async {
    await seedGyms(db, [homeGym, bigGym], active: homeGym);
    await pumpFitbodApp(tester, db);
    await pushRoute(tester, gymsRoute);

    await tapKey(tester, 'gym_home');
    expect(find.byType(GymEditorScreen), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Home'), findsOneWidget);
    // No presets for a gym that is already there.
    expect(find.byKey(const Key('gym_preset_home')), findsNothing);
    await tester.enterText(find.byKey(const Key('gym_name')), 'Flat');
    await scrollTo(tester, 'gym_group_cardio');
    await tapKey(tester, 'gym_group_cardio');
    expect(find.text('Cardio  12 of 12'), findsOneWidget);
    await scrollTo(tester, 'gym_search', up: true);
    await tester.enterText(find.byKey(const Key('gym_search')), 'flat');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('gym_category_cardio')), findsNothing);
    await tapKey(tester, 'gym_equipment_flat-bench');
    await tester.enterText(find.byKey(const Key('gym_search')), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('No equipment matches \u201czzz\u201d.'), findsOneWidget);
    await tapKey(tester, 'gym_save');

    final gyms = await savedGyms();
    expect([for (final gym in gyms) gym.name], ['Flat', 'Iron Works']);
    expect(gyms.first.equipment, {
      GymItem.dumbbell,
      GymItem.adjustableBench,
      for (final item in itemsOf(EquipmentCategory.cardio)) item.id,
    });
    expect(await activeGymId(), 'home');
    await closeApp(tester);
  });

  testWidgets('the gym trained at is switched from Today', (tester) async {
    await seedGyms(db, [homeGym, bigGym], active: homeGym);
    await pumpFitbodApp(tester, db);
    await openTab(tester, 'Today');
    final chip = find.byKey(const Key('gym_chip'));
    expect(chip, findsOneWidget);
    expect(
      find.descendant(of: chip, matching: find.text('Home')),
      findsOneWidget,
    );
    await tester.tap(chip);
    await tester.pumpAndSettle();
    expect(find.text('Where do you train today?'), findsOneWidget);
    await tester.tap(find.text('Iron Works'));
    await tester.pumpAndSettle();
    // Today only: the usual gym stays.
    expect(await activeGymId(), 'home');
    expect(
      find.descendant(of: chip, matching: find.text('Iron Works · today')),
      findsOneWidget,
    );

    await tester.tap(chip);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit gym'));
    await tester.pumpAndSettle();
    expect(find.byType(GymEditorScreen), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Iron Works'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('another gym is chosen, copied and deleted', (tester) async {
    await seedGyms(db, [homeGym, bigGym], active: homeGym);
    await pumpFitbodApp(tester, db);
    await pushRoute(tester, gymsRoute);

    await tapKey(tester, 'gym_active_big');
    expect(await activeGymId(), 'big');
    await tapKey(tester, 'gym_none');
    expect(await activeGymId(), isNull);
    await tapKey(tester, 'gym_active_big');

    await tapKey(tester, 'gym_more_big');
    await tester.tap(find.text('Duplicate'));
    await tester.pumpAndSettle();
    expect(find.text('Iron Works (copy)'), findsOneWidget);
    final copy = (await savedGyms()).last;
    expect(copy.equipment, bigGym.items);
    expect(copy.id, isNot('big'));

    // Deleting asks first; the gym trained at hands over to the next.
    await tapKey(tester, 'gym_more_big');
    await tester.tap(find.text('Delete gym'));
    await tester.pumpAndSettle();
    expect(find.text('Delete Iron Works?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(await savedGyms(), hasLength(3));

    await tapKey(tester, 'gym_more_big');
    await tester.tap(find.text('Delete gym'));
    await tester.pumpAndSettle();
    await tapKey(tester, 'gym_delete_confirm');
    expect(find.text('Iron Works'), findsNothing);
    expect([for (final gym in await savedGyms()) gym.id], ['home', copy.id]);
    expect(await activeGymId(), 'home');
    await closeApp(tester);
  });
}
