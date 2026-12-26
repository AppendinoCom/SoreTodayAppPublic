import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/app/routes.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/health/health_log.dart';
import 'package:soretoday/data/health/health_providers.dart';
import 'package:soretoday/domain/health/health_store.dart';
import 'package:soretoday/features/body_weight/weight_tab.dart';

import 'body_harness.dart';
import '../../support/fake_health_store.dart';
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

final _bodyPage = find.byKey(const Key('progress_page_body'));

Future<void> _pull(WidgetTester tester, Finder scrollable) async {
  await tester.fling(scrollable, const Offset(0, 500), 1200);
  await tester.pumpAndSettle();
}

void main() {
  late AppDatabase db;

  setUp(() async {
    db = testDatabase();
    await seedTraining(db);
  });
  tearDown(() => db.close());

  Future<void> reading() =>
      HealthLog(db).mark(HealthRecordKind.bodyReading, 'on', trainingNow);

  testWidgets('pulling Progress → Body reads the store and says how it went', (
    tester,
  ) async {
    await reading();
    final health = FakeHealthStore()
      ..body.addAll([_sample('a', 9, 82), _sample('b', 5, 81.8)]);
    await pumpBodyApp(tester, db, health: health);
    await goTo(tester, '$progressRoute/body');
    // Read once when the page opens.
    expect(health.bodyReads, 1);
    expect(find.text('Updated just now'), findsOneWidget);
    expect(find.textContaining('Weight 2 ('), findsOneWidget);

    health.body.add(_sample('c', 1, 81.5));
    await _pull(tester, _bodyPage);
    expect(health.bodyReads, 2);
    expect(find.textContaining('1 new reading'), findsOneWidget);
    expect(find.textContaining('Weight 3 ('), findsOneWidget);
    expect(find.text('81.5 kg'), findsWidgets);

    await _pull(tester, _bodyPage);
    expect(find.textContaining('Nothing new in'), findsOneWidget);

    health.failBodyRead = true;
    await _pull(tester, _bodyPage);
    expect(find.textContaining("Couldn't read"), findsOneWidget);
    // The shown data is from the read before: never "Updated" now.
    expect(find.textContaining('Updated just now'), findsNothing);
    expect(
      find.textContaining('Last read less than a minute ago'),
      findsOneWidget,
    );
    await closeApp(tester);
  });

  testWidgets('no pull to refresh while the store is not read', (tester) async {
    final health = FakeHealthStore()..body.add(_sample('a', 3, 82));
    await pumpBodyApp(tester, db, health: health);
    await goTo(tester, '$progressRoute/body');
    expect(find.byKey(const Key('body_health_footnote')), findsNothing);
    await _pull(tester, _bodyPage);
    expect(find.byType(RefreshProgressIndicator), findsNothing);
    expect(health.bodyReads, 0);
    await closeApp(tester);
  });

  testWidgets('the Body page pulls too, and reads everything again', (
    tester,
  ) async {
    await reading();
    final health = FakeHealthStore()..body.add(_sample('a', 3, 82));
    await pumpBodyApp(tester, db, health: health);
    await goTo(tester, bodyWeightRoute);
    final list = find
        .descendant(
          of: find.byType(WeightTab),
          matching: find.byType(Scrollable),
        )
        .first;
    health.body.add(_sample('b', 1, 81.7));
    await _pull(tester, list);
    expect(find.textContaining('1 new reading'), findsOneWidget);

    await tester.tap(find.byKey(const Key('body_read_all_health')));
    await tester.pumpAndSettle();
    expect(health.bodyReadFroms.last, DateTime.utc(2000));
    await closeApp(tester);
  });

  testWidgets('back in the front, a new reading shows without a pull', (
    tester,
  ) async {
    await reading();
    final health = FakeHealthStore()..body.add(_sample('a', 3, 82));
    await pumpBodyApp(tester, db, health: health);
    await goTo(tester, '$progressRoute/body');
    expect(find.text('82.0 kg'), findsWidgets);

    health.body.add(_sample('b', 0, 80.9));
    // What the app runs on resume (keepHealthCurrent).
    final container = ProviderScope.containerOf(tester.element(_bodyPage));
    await tester.runAsync(() => container.read(healthSyncProvider).run());
    await tester.pumpAndSettle();
    expect(find.text('80.9 kg'), findsWidgets);
    await closeApp(tester);
  });

  // A lifter's page: years of scale history, the newest reading weeks
  // old, one weight in the wrong unit, body fat since 2015.
  testWidgets('old and odd readings give honest cards', (tester) async {
    await reading();
    final health = FakeHealthStore()
      ..body.addAll([
        for (var i = 0; i < 8; i++) _sample('w$i', 61 + i * 3, 82.5 + i % 2),
        _sample('lb', 62, 37.42),
        _sample('f0', 4000, 12.8, HealthBodyMetric.bodyFat),
        _sample('f1', 80, 16.5, HealthBodyMetric.bodyFat),
        _sample('f2', 10, 17, HealthBodyMetric.bodyFat),
      ]);
    await pumpBodyApp(tester, db, health: health);
    await goTo(tester, '$progressRoute/body');
    expect(
      find.textContaining('No weigh-in in the last 4 weeks. Latest: 82.5 kg'),
      findsOneWidget,
    );
    expect(find.textContaining('+0.5 points since Sep'), findsOneWidget);
    final fatCard = find.byKey(const Key('body_fat_card'));
    expect(
      find.descendant(of: fatCard, matching: find.textContaining('2015')),
      findsNothing,
    );
    final weightCard = find.byKey(const Key('body_weight_card'));
    expect(
      find.descendant(of: weightCard, matching: find.textContaining('+')),
      findsNothing,
    );
    expect(find.textContaining('1 left out as unlikely'), findsOneWidget);
    await closeApp(tester);
  });
}
