import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/app/routes.dart';
import 'package:soretoday/data/body_weight_repository.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/domain/body_weight/body_weight.dart';
import 'package:soretoday/domain/health/health_store.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';

import 'package:soretoday/features/body_weight/weight_tab.dart';

import 'body_harness.dart';
import '../../support/fake_health_store.dart';
import '../../support/free_app.dart';
import '../../support/test_database.dart';
import '../../support/training_app.dart';
import '../../support/workouts_nav.dart';

HealthBodySample _sample(
  String id,
  int daysAgo,
  double value, [
  HealthBodyMetric metric = HealthBodyMetric.weight,
]) => HealthBodySample(
  sampleId: id,
  metric: metric,
  at: trainingNow.subtract(Duration(days: daysAgo, hours: 2)),
  value: value,
  source: 'Scale',
);

/// A scale's month: weight, body fat and lean mass on two days.
FakeHealthStore _withScale() => FakeHealthStore()
  ..body.addAll([
    _sample('w1', 20, 82.4),
    _sample('f1', 20, 20, HealthBodyMetric.bodyFat),
    _sample('l1', 20, 62, HealthBodyMetric.leanMass),
    _sample('w2', 2, 81.0),
    _sample('f2', 2, 19, HealthBodyMetric.bodyFat),
    _sample('l2', 2, 62.4, HealthBodyMetric.leanMass),
  ]);

/// The Weight tab's list.
final _bodyList = find
    .descendant(of: find.byType(WeightTab), matching: find.byType(Scrollable))
    .first;

Future<void> _openBodyScreen(WidgetTester tester) async {
  await goTo(tester, bodyWeightRoute);
}

void main() {
  late AppDatabase db;

  setUp(() async {
    db = testDatabase();
    await seedTraining(db);
  });
  tearDown(() => db.close());

  testWidgets('the empty Progress card offers Health first, then reads it', (
    tester,
  ) async {
    final health = _withScale();
    await pumpBodyApp(tester, db, health: health);
    await goTo(tester, progressRoute);
    final useHealth = find.byKey(const Key('progress_use_health'));
    await tester.scrollUntilVisible(
      useHealth,
      200,
      scrollable: find.byType(Scrollable).hitTestable().first,
    );
    expect(find.byKey(const Key('progress_log_weight')), findsOneWidget);
    // Nothing is asked until the lifter taps.
    expect(health.bodyAccessAsks, 0);

    await tapOn(tester, useHealth);
    expect(health.bodyAccessAsks, 1);
    expect(useHealth, findsNothing);
    expect(find.text('81.0 kg'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('the Body page shows the weight, composition and its source', (
    tester,
  ) async {
    final health = _withScale();
    await pumpBodyApp(tester, db, health: health);
    await _openBodyScreen(tester);
    expect(find.byKey(const Key('body_composition')), findsNothing);

    await tapOn(tester, find.byKey(const Key('body_use_health')));
    expect(find.byKey(const Key('body_use_health')), findsNothing);
    expect(find.byKey(const Key('body_health_note')), findsOneWidget);
    expect(find.text('81.0 kg'), findsWidgets);
    for (final key in ['body_fat', 'lean_mass', 'fat_mass']) {
      await tester.scrollUntilVisible(
        find.byKey(Key('composition_$key')),
        200,
        scrollable: _bodyList,
      );
    }
    // 81 kg at 19 % is 15.39 kg of fat.
    expect(find.text('15.4 kg'), findsOneWidget);
    expect(find.text('19 %'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('a weight typed for a day wins over the store\'s', (
    tester,
  ) async {
    final health = _withScale();
    await pumpBodyApp(tester, db, health: health);
    await _openBodyScreen(tester);
    await tapOn(tester, find.byKey(const Key('body_use_health')));

    final day = _sample('w2', 2, 81).day;
    final row = find.byKey(ValueKey('weigh_in_$day'));
    await tester.scrollUntilVisible(row, 200, scrollable: _bodyList);
    await tapOn(tester, row);
    expect(find.byKey(const Key('weigh_in_from_health')), findsOneWidget);
    expect(find.byKey(const Key('weigh_in_delete')), findsNothing);
    await tester.enterText(find.byKey(const Key('weigh_in_weight')), '80.2');
    await tapOn(tester, find.byKey(const Key('weigh_in_save')));

    final typed = await BodyWeightRepository(db).all();
    expect(typed.map((w) => (w.day, w.kilograms)), [(day, 80.2)]);
    expect(find.text('80.2 kg'), findsWidgets);
    await closeApp(tester);
  });

  testWidgets('allowed but nothing there: says so, without blaming', (
    tester,
  ) async {
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    await _openBodyScreen(tester);
    await tapOn(tester, find.byKey(const Key('body_use_health')));
    expect(
      find.textContaining('Nothing came from Health Connect'),
      findsWidgets,
    );
    expect(find.byKey(const Key('body_log')), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('a store that cannot be opened is said and nothing changes', (
    tester,
  ) async {
    await pumpBodyApp(tester, db, health: FakeHealthStore(grant: false));
    await _openBodyScreen(tester);
    await tapOn(tester, find.byKey(const Key('body_use_health')));
    expect(find.text('Could not open Health Connect'), findsOneWidget);
    expect(find.byKey(const Key('body_use_health')), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('no store on the phone: only logging by hand', (tester) async {
    await pumpBodyApp(
      tester,
      db,
      health: FakeHealthStore(state: HealthAvailability.unavailable),
    );
    await _openBodyScreen(tester);
    expect(find.byKey(const Key('body_use_health')), findsNothing);
    expect(find.byKey(const Key('body_log')), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('a typed weigh-in already there stays the headline', (
    tester,
  ) async {
    await BodyWeightRepository(db).save(
      WeighIn(id: 'typed', day: CalendarDay.of(trainingNow), kilograms: 79.6),
    );
    await pumpBodyApp(tester, db, health: _withScale());
    await _openBodyScreen(tester);
    await tapOn(tester, find.byKey(const Key('body_use_health')));
    expect(find.text('79.6 kg'), findsWidgets);
    await closeApp(tester);
  });
}
