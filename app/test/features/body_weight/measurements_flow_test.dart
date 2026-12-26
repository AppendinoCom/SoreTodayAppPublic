import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/body_measurement_repository.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/domain/body/measurement.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/features/body_weight/day_value_chart.dart';

import '../../support/free_app.dart';
import '../../support/test_database.dart';
import '../../support/training_app.dart';
import 'body_harness.dart';

void main() {
  late AppDatabase db;
  late BodyMeasurementRepository measurements;

  setUp(() async {
    db = testDatabase();
    measurements = BodyMeasurementRepository(db);
    await seedTraining(db);
  });
  tearDown(() => db.close());

  testWidgets('measurements are logged, charted, edited and deleted', (
    tester,
  ) async {
    await pumpBodyApp(tester, db);
    await openBody(tester);
    expect(find.text('Body'), findsWidgets);
    await tapOn(tester, find.byKey(const Key('body_tab_measurements')));
    expect(find.text('Not measured'), findsNWidgets(14));

    await tapOn(tester, find.byKey(const Key('measure_log')));
    await tester.enterText(
      find.byKey(const Key('measure_field_waist')),
      '84,5',
    );
    await tester.enterText(
      find.byKey(const Key('measure_field_body_fat')),
      '18',
    );
    await tester.enterText(find.byKey(const Key('measure_field_neck')), '900');
    await tapOn(tester, find.byKey(const Key('measure_save')));
    // The impossible neck keeps the sheet open and saves nothing.
    expect(find.text('Enter a sensible value'), findsOneWidget);
    expect(await measurements.all(), isEmpty);
    await tester.enterText(find.byKey(const Key('measure_field_neck')), '');
    await tapOn(tester, find.byKey(const Key('measure_save')));

    final saved = await measurements.all();
    expect(
      {for (final m in saved) m.kind: m.value},
      {MeasurementKind.bodyFat: 18, MeasurementKind.waist: 84.5},
    );
    expect(find.text('84.5 cm'), findsOneWidget);
    expect(find.text('18.0 %'), findsOneWidget);

    // An older one makes a chart and a change.
    await measurements.save(
      Measurement(
        id: 'old',
        day: CalendarDay(2026, 11, 20),
        kind: MeasurementKind.waist,
        value: 86,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('−1.5 cm'), findsOneWidget);
    await tapOn(tester, find.byKey(const Key('measure_kind_waist')));
    expect(find.byType(DayValueChart), findsOneWidget);

    await tapOn(tester, find.byKey(const Key('measure_entry_2026-11-20')));
    await tapOn(tester, find.byKey(const Key('measure_delete')));
    expect(find.text('Measurement deleted'), findsOneWidget);
    expect(find.byType(DayValueChart), findsNothing);
    await tapOn(tester, find.text('Undo'));
    expect(
      (await measurements.all()).where((m) => m.id == 'old'),
      hasLength(1),
    );
  });

  testWidgets('with pounds lengths are in inches', (tester) async {
    await SettingsRepository(db).put(AppPrefs.keyWeightUnit, 'lb');
    await measurements.save(
      Measurement(
        id: 'a',
        day: CalendarDay(2026, 12, 4),
        kind: MeasurementKind.chest,
        value: 101.6,
      ),
    );
    await pumpBodyApp(tester, db, dark: true);
    await openBody(tester);
    await tapOn(tester, find.byKey(const Key('body_tab_measurements')));
    expect(find.text('40.0 in'), findsOneWidget);
    await tapOn(tester, find.byKey(const Key('measure_log')));
    await tester.enterText(find.byKey(const Key('measure_field_chest')), '41');
    await tapOn(tester, find.byKey(const Key('measure_save')));
    final today = (await measurements.all()).firstWhere((m) => m.id != 'a');
    expect(today.value, closeTo(104.14, 1e-9));
  });
}
