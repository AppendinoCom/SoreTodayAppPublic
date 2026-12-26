import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/features/shell/floating_tab_bar.dart';
import 'package:soretoday/app/routes.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/gym_providers.dart';
import 'package:soretoday/features/exercises/exercise_list_logic.dart';
import 'package:soretoday/features/exercises/exercise_picker_screen.dart';

import '../support/exercise_filter.dart';
import '../support/fitbod_app.dart';
import '../support/test_database.dart';
import '../support/training_app.dart';

void main() {
  late AppDatabase db;

  setUp(() async {
    db = testDatabase();
    await seedTraining(db);
    await seedGymLibrary(db);
  });
  tearDown(() => db.close());

  const gymPill = Key('exercise_filter_gym');

  testWidgets('the picker offers only what the gym allows, until told not to', (
    tester,
  ) async {
    await seedGyms(db, [homeGym], active: homeGym);
    await pumpFitbodApp(tester, db);
    await pushRoute(tester, exercisePickerRoute);
    expect(find.byType(ExercisePickerScreen), findsOneWidget);

    // The gym has dumbbells and a bench: the bench press with the
    // barbell is not offered, also not among what was trained last.
    expect(find.text('Showing Home'), findsOneWidget);
    expect(find.text('Bench Press'), findsNothing);
    // An exercise that does not say what it needs is not ruled out.
    expect(find.text('Cable Curl'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('exercise_picker_search')),
      'pu',
    );
    await tester.pumpAndSettle();
    expect(find.text('Push-Up'), findsOneWidget);
    expect(find.text('Diamond Push-Up'), findsOneWidget);
    expect(find.text('Pull-Up'), findsNothing);
    expect(find.text('Cable Pushdown'), findsNothing);
    expect(find.text('2 more outside Home'), findsOneWidget);

    await tester.tap(find.byKey(const Key('exercise_filter_show_all')));
    await tester.pumpAndSettle();
    expect(find.text('Pull-Up'), findsOneWidget);
    expect(find.text('Cable Pushdown'), findsOneWidget);
    expect(find.byKey(const Key('exercise_filter_show_all')), findsNothing);

    // The switch in the filter sheet turns the filter on again.
    await openFilter(tester);
    await tapInFilter(tester, gymPill);
    await filterDone(tester);
    expect(find.text('Pull-Up'), findsNothing);
    expect(find.text('Push-Up'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('the Exercises tab follows the gym the lifter trains at', (
    tester,
  ) async {
    await seedGyms(db, [homeGym, bigGym], active: bigGym);
    await pumpFitbodApp(tester, db);
    await openExercises(tester);
    expect(find.text('Showing Iron Works'), findsOneWidget);
    final search = find.byType(TextField).first;
    await tester.enterText(search, 'pu');
    await tester.pumpAndSettle();
    // A cable and a bar to hang from are there.
    expect(find.text('Pull-Up'), findsOneWidget);
    expect(find.text('Cable Pushdown'), findsOneWidget);
    expect(find.byKey(const Key('exercise_filter_show_all')), findsNothing);

    // The lifter moves to the gym at home: the list follows.
    final container = ProviderScope.containerOf(
      tester.element(find.byType(FloatingTabBar, skipOffstage: false)),
    );
    await container.read(gymsProvider.notifier).setActive(homeGym.id);
    await tester.pumpAndSettle();
    expect(find.text('Showing Home'), findsOneWidget);
    expect(find.text('Pull-Up'), findsNothing);
    expect(find.text('2 more outside Home'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('without a gym there is no gym filter', (tester) async {
    await pumpFitbodApp(tester, db);
    await pushRoute(tester, exercisePickerRoute);
    expect(find.byKey(gymPill), findsNothing);
    expect(find.text('Bench Press'), findsOneWidget);
    await closeApp(tester);
  });

  test('the gym is no narrowing of the list', () {
    const filter = ExerciseFilter(gym: homeGym);
    expect(filter.isActive, isFalse);
    expect(filter.copyWith(gym: () => null).gym, isNull);
    expect(filter.copyWith(query: 'a').gym, homeGym);
  });
}
