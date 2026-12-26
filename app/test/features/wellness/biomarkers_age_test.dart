import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/wellness/wellness_repository.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/domain/wellness/wellness_day.dart';
import 'package:soretoday/features/shell/floating_tab_bar.dart';

import '../../support/fake_health_store.dart';
import '../../support/test_database.dart';
import '../../support/training_app.dart';
import '../../support/under_bars.dart';
import '../body_weight/body_harness.dart';
import 'readiness_harness.dart';

// The biomarker tiles, a trend page and the biological age card and page
// of the Wellness tab (docs/WELLNESS.md parts 8 and 9).

const _section = Key('wellness_biomarkers');
const _age = Key('wellness_biological_age');

Finder _in(Key parent, Finder child) =>
    find.descendant(of: find.byKey(parent), matching: child);

String _caption(WidgetTester tester, String marker) =>
    tester.widget<Text>(find.byKey(Key('biomarker_${marker}_caption'))).data!;

Future<void> _openWellness(WidgetTester tester) async {
  await tester.tap(
    find.descendant(
      of: find.byType(FloatingTabBar),
      matching: find.text('Wellness'),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _reveal(WidgetTester tester, Key key) async {
  await revealClear(tester, find.byKey(key));
  await tester.pumpAndSettle();
}

/// [nights] days before today with steps only: no heart baseline.
Future<void> _stepsOnly(AppDatabase db, int nights) async {
  final repository = WellnessRepository(db);
  for (var back = nights; back >= 0; back--) {
    await repository.put(
      WellnessDay(
        day: readinessToday.addDays(-back),
        steps: 8000,
        nightHr: 55,
        restingKind: RestingKind.night,
      ),
      trainingNow,
    );
  }
}

void main() {
  late AppDatabase db;

  setUp(() async {
    db = testDatabase();
    await seedTraining(db);
  });
  tearDown(() => db.close());

  group('biomarkers', () {
    testWidgets('tiles with a baseline: average and normal range', (
      tester,
    ) async {
      await wellnessOn(db);
      await watchNights(db);
      await pumpBodyApp(tester, db, health: FakeHealthStore());
      await _openWellness(tester);
      await _reveal(tester, _section);
      expect(_in(_section, find.byKey(const Key('range_strip'))), findsWidgets);
      // 52 and 54 in turn, today 53: the 7-day average and the normal.
      expect(_caption(tester, 'nightHr'), '7-day 53 · normal 52–55');
      expect(_caption(tester, 'hrv'), startsWith('7-day 60 · normal '));
      expect(find.text('SDNN'), findsOneWidget);
      expect(
        tester
            .widget<Text>(find.byKey(const Key('biomarker_nightHr_value')))
            .textSpan!
            .toPlainText(),
        '53 bpm',
      );
    });

    testWidgets('without a baseline: the nights so far, no range', (
      tester,
    ) async {
      await wellnessOn(db);
      await _stepsOnly(db, 4);
      await pumpBodyApp(tester, db, health: FakeHealthStore());
      await _openWellness(tester);
      await _reveal(tester, _section);
      expect(
        _caption(tester, 'nightHr'),
        '7-day 55 · No normal yet · 4 of 7 days',
      );
      // Steps have no range at all: only the average.
      expect(_caption(tester, 'steps'), '7-day 8,000');
      expect(find.byKey(const Key('biomarker_hrv')), findsNothing);
    });

    testWidgets('a value outside the normal is marked', (tester) async {
      await wellnessOn(db);
      await watchNights(db, nightHr: 62, hrv: 40);
      await pumpBodyApp(tester, db, health: FakeHealthStore());
      await _openWellness(tester);
      await _reveal(tester, _section);
      String value(String marker) => tester
          .widget<Text>(find.byKey(Key('biomarker_${marker}_value')))
          .textSpan!
          .toPlainText();
      expect(value('nightHr'), '62 bpm ↑');
      expect(value('hrv'), '40 ms ↓');
    });

    testWidgets('a tile opens its trend page', (tester) async {
      await wellnessOn(db);
      await watchNights(db);
      await pumpBodyApp(tester, db, health: FakeHealthStore());
      await _openWellness(tester);
      await _reveal(tester, const Key('biomarker_nightHr'));
      await tester.tap(find.byKey(const Key('biomarker_nightHr')));
      await tester.pumpAndSettle();
      expect(find.text('Night heart rate'), findsOneWidget);
      expect(find.text('During sleep'), findsOneWidget);
      expect(find.byKey(const Key('marker_chart')), findsOneWidget);
      // 26 nights in 30 days.
      expect(_in(const Key('marker_trend'), find.text('26')), findsOneWidget);
      expect(find.text('In your normal range'), findsOneWidget);
      expect(find.text('About this number'), findsOneWidget);
      await tester.tap(find.text('7 days'));
      await tester.pumpAndSettle();
      expect(_in(const Key('marker_trend'), find.text('7')), findsOneWidget);
      await tester.tap(find.text('6 months'));
      await tester.pumpAndSettle();
      expect(find.textContaining('One bar a week'), findsOneWidget);
    });

    testWidgets('the Biomarkers switch off hides the tiles', (tester) async {
      await wellnessOn(db, more: {WellnessPrefs.keyBiomarkersShown: false});
      await watchNights(db);
      await pumpBodyApp(tester, db, health: FakeHealthStore());
      await _openWellness(tester);
      expect(find.byKey(_section), findsNothing);
    });
  });

  group('biological age', () {
    testWidgets('enough data: the card and its page', (tester) async {
      await wellnessOn(db, more: {AppPrefs.keyBirthYear: 1988});
      await watchNights(db);
      await pumpBodyApp(tester, db, health: FakeHealthStore());
      await _openWellness(tester);
      await _reveal(tester, _age);
      final value = tester
          .widget<Text>(find.byKey(const Key('biological_age_value')))
          .data!;
      expect(value, matches(RegExp(r'^\d\d\.\d$')));
      expect(_in(_age, find.textContaining('your age of 38')), findsOneWidget);
      expect(_in(_age, find.text('Estimate')), findsOneWidget);
      await tester.tap(find.byKey(_age));
      await tester.pumpAndSettle();
      expect(find.text('What moves it'), findsOneWidget);
      expect(find.byKey(const Key('age_factor_sleep')), findsOneWidget);
      expect(find.byKey(const Key('age_factor_hrv')), findsOneWidget);
      // No check-in: stress is left out and says why.
      await revealClear(
        tester,
        find.byKey(const Key('age_factor_stress_left_out')),
      );
      expect(find.text('Needs the check-in'), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const Key('biological_age_sum'))).data,
        '= $value',
      );
      await revealClear(
        tester,
        find.byKey(const Key('biological_age_not_medical')),
      );
      expect(find.textContaining('Not a medical number'), findsOneWidget);
    });

    testWidgets('too little data: the card counts the nights, the page '
        'offers the ways in', (tester) async {
      await wellnessOn(db, more: {AppPrefs.keyBirthYear: 1996});
      await pumpBodyApp(tester, db, health: FakeHealthStore());
      await _openWellness(tester);
      await _reveal(tester, _age);
      expect(
        find.byKey(const Key('biological_age_too_little')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('biological_age_value')), findsNothing);
      await tester.tap(find.byKey(_age));
      await tester.pumpAndSettle();
      expect(find.text('Not enough to estimate yet'), findsOneWidget);
      expect(find.byKey(const Key('biological_age_connect')), findsOneWidget);
      expect(find.byKey(const Key('biological_age_check_in')), findsOneWidget);
      expect(find.text('What it will use'), findsOneWidget);
      expect(find.byKey(const Key('age_factor_activity')), findsOneWidget);
      expect(
        find.byKey(const Key('age_factor_sleep_left_out')),
        findsOneWidget,
      );
    });

    testWidgets('without a birth year the card asks for it and leads to it', (
      tester,
    ) async {
      await wellnessOn(db);
      await watchNights(db);
      await pumpBodyApp(tester, db, health: FakeHealthStore());
      await _openWellness(tester);
      await _reveal(tester, _age);
      expect(
        find.text(
          'It needs your birth year. Add it where your heart rate zones '
          'are set.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('biological_age_add_birth_year')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('settings_birth_year')), findsOneWidget);
    });

    testWidgets('the Biological age switch off hides the card', (tester) async {
      await wellnessOn(
        db,
        more: {
          AppPrefs.keyBirthYear: 1988,
          WellnessPrefs.keyBiologicalAgeShown: false,
        },
      );
      await watchNights(db);
      await pumpBodyApp(tester, db, health: FakeHealthStore());
      await _openWellness(tester);
      await _reveal(tester, _section);
      expect(find.byKey(_age), findsNothing);
    });

    testWidgets('Wellness off: no tab, so no card and no tiles', (
      tester,
    ) async {
      await setPrefs(db, {AppPrefs.keyBirthYear: 1988});
      await watchNights(db);
      await pumpBodyApp(tester, db, health: FakeHealthStore());
      expect(
        find.descendant(
          of: find.byType(FloatingTabBar),
          matching: find.text('Wellness'),
        ),
        findsNothing,
      );
      expect(find.byKey(_age), findsNothing);
      expect(find.byKey(_section), findsNothing);
    });
  });
}
