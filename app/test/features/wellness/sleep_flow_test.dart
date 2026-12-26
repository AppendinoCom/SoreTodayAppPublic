import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/health/health_log.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/data/wellness/check_in_repository.dart';
import 'package:soretoday/data/wellness/wellness_repository.dart';
import 'package:soretoday/domain/settings/wellness_prefs.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/wellness/check_in.dart';
import 'package:soretoday/domain/wellness/wellness_day.dart';
import 'package:soretoday/features/shell/floating_tab_bar.dart';

import '../../support/fake_health_store.dart';
import '../../support/free_app.dart';
import '../../support/test_database.dart';
import '../../support/training_app.dart';
import '../body_weight/body_harness.dart';

final _today = CalendarDay.of(trainingNow);

const _card = Key('wellness_sleep_card');
const _dial = Key('wellness_dial_sleep');

Future<void> _prefs(
  AppDatabase db, [
  Map<String, Object> more = const {},
]) async {
  final settings = SettingsRepository(db);
  await settings.put(WellnessPrefs.keyEnabled, true);
  for (final entry in more.entries) {
    await settings.put(entry.key, entry.value);
  }
}

/// A health store connected, its sleep and heart data asked for.
Future<void> _connected(AppDatabase db) async {
  final log = HealthLog(db);
  await log.enable(trainingNow);
  await log.mark(HealthRecordKind.wellnessAccess, 'on', trainingNow);
}

/// The spec's good night (§2.4): 432 of 470 min asleep, two awakenings,
/// deep 62, REM 95, day HR 72, night HR 56.
Future<void> _watchNight(AppDatabase db, {bool stages = true}) =>
    WellnessRepository(db).put(
      WellnessDay(
        day: _today,
        sleep: NightSleep(
          start: _today.addDays(-1).at(23, 24),
          end: _today.at(7, 14),
          asleepFrom: _today.addDays(-1).at(23, 24),
          asleepTo: _today.at(7, 14),
          asleepMinutes: 432,
          inBedMinutes: 470,
          awakeMinutes: 38,
          awakenings: 2,
          hasStages: stages,
          deepMinutes: stages ? 62 : null,
          remMinutes: stages ? 95 : null,
          lightMinutes: stages ? 275 : null,
          source: 'Apple Watch',
          stages: stages
              ? const [
                  SleepSegment(SleepStageKind.light, 0, 100),
                  SleepSegment(SleepStageKind.deep, 100, 62),
                  SleepSegment(SleepStageKind.rem, 170, 95),
                  SleepSegment(SleepStageKind.light, 265, 175),
                ]
              : const [],
        ),
        dayHr: 72,
        nightHr: 56,
        hrv: 50,
        hrvKind: HrvKind.sdnn,
      ),
      trainingNow,
    );

/// A night typed in this morning's check-in: 23:00 to 06:00, quality 4.
Future<void> _typedNight(AppDatabase db) => CheckInRepository(db).save(
  CheckIn(
    day: _today,
    soreness: 2,
    rested: 4,
    stress: 2,
    answeredAt: trainingNow,
    bedtime: const ClockTime(23, 0),
    wakeTime: const ClockTime(6, 0),
    sleepQuality: 4,
  ),
);

Future<void> _openTab(WidgetTester tester, AppDatabase db) async {
  await pumpBodyApp(tester, db, health: FakeHealthStore());
  await openTab(tester, 'Wellness');
}

String? _dialValue(WidgetTester tester) => find
    .descendant(of: find.byKey(_dial), matching: find.byType(Text))
    .evaluate()
    .map((e) => (e.widget as Text).data)
    .first;

void main() {
  late AppDatabase db;

  setUp(() async {
    db = testDatabase();
    await seedTraining(db);
  });
  tearDown(() => db.close());

  testWidgets('a measured night with stages: dial, card and page', (
    tester,
  ) async {
    await _prefs(db);
    await _connected(db);
    await _watchNight(db);
    await _openTab(tester, db);
    // No birth year (deep target 13 %) and no earlier nights (bedtime
    // consistency drops out): 88.9 → 89.
    expect(_dialValue(tester), '89');
    expect(
      find.descendant(of: find.byKey(_dial), matching: find.text('Great')),
      findsOneWidget,
    );
    expect(find.byKey(_card), findsOneWidget);
    expect(find.byKey(const Key('sleep_stage_bar')), findsOneWidget);
    expect(find.byKey(const Key('wellness_sleep_tonight')), findsOneWidget);
    expect(find.byKey(const Key('sleep_logged_chip')), findsNothing);

    await tapOn(tester, find.byKey(_card));
    expect(find.byKey(const Key('sleep_score_card')), findsOneWidget);
    expect(find.byKey(const Key('sleep_hypnogram')), findsOneWidget);
    expect(find.text('Apple Watch'), findsNothing);
    expect(find.textContaining('Apple Watch'), findsOneWidget);
    await reveal(tester, find.byKey(const Key('sleep_contributors')));
    expect(
      find.textContaining('Heart rate dip', findRichText: true),
      findsOneWidget,
    );
    expect(
      find.textContaining('Deep sleep', findRichText: true),
      findsOneWidget,
    );
    expect(find.byKey(const Key('sleep_missing_parts')), findsOneWidget);
    await reveal(tester, find.byKey(const Key('sleep_needed')));
    expect(find.byKey(const Key('sleep_bank')), findsOneWidget);
  });

  testWidgets('a measured night without stages: no stage bar, no stages', (
    tester,
  ) async {
    await _prefs(db);
    await _connected(db);
    await _watchNight(db, stages: false);
    await _openTab(tester, db);
    expect(find.byKey(_card), findsOneWidget);
    expect(find.byKey(const Key('sleep_stage_bar')), findsNothing);
    await tapOn(tester, find.byKey(_card));
    expect(find.byKey(const Key('sleep_stages')), findsNothing);
    expect(find.textContaining('Deep sleep', findRichText: true), findsNothing);
    await reveal(tester, find.byKey(const Key('sleep_missing_parts')));
    expect(
      find.textContaining('No stages were recorded for this night'),
      findsOneWidget,
    );
  });

  testWidgets('a typed night reads as typed: in bed, no stages', (
    tester,
  ) async {
    await _prefs(db, {WellnessPrefs.keyDailyCheckIn: true});
    await _typedNight(db);
    await _openTab(tester, db);
    // 420 of 480 min, quality 4, no usual bedtime yet: 79.
    expect(_dialValue(tester), '79');
    expect(find.byKey(_card), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(_card),
        matching: find.textContaining('in bed ·', findRichText: true),
      ),
      findsOneWidget,
    );
    expect(find.textContaining('asleep ·', findRichText: true), findsNothing);
    expect(find.byKey(const Key('sleep_stage_bar')), findsNothing);
    expect(find.byKey(const Key('sleep_logged_chip')), findsOneWidget);
    // A logged night is a night: no "No sleep data" reason.
    expect(find.byKey(const Key('wellness_dials_reason')), findsNothing);

    await tapOn(tester, find.byKey(_card));
    expect(find.text('Logged by you'), findsOneWidget);
    expect(find.textContaining('Quality', findRichText: true), findsOneWidget);
    expect(find.textContaining('Efficiency', findRichText: true), findsNothing);
    expect(find.byKey(const Key('sleep_stages')), findsNothing);
    await reveal(tester, find.byKey(const Key('sleep_logged_note')));
    expect(find.byKey(const Key('sleep_logged_note')), findsOneWidget);
  });

  testWidgets('no night: no Sleep card, the dial says why', (tester) async {
    await _prefs(db);
    await _connected(db);
    await _openTab(tester, db);
    expect(find.byKey(_card), findsNothing);
    expect(find.text('No sleep data for last night'), findsOneWidget);
    expect(_dialValue(tester), '–');
  });

  testWidgets('learning: Readiness learns while Sleep is scored', (
    tester,
  ) async {
    await _prefs(db);
    await _connected(db);
    await _watchNight(db);
    await _openTab(tester, db);
    expect(find.textContaining('Learning your normal'), findsOneWidget);
    expect(_dialValue(tester), '89');
  });

  testWidgets('the Sleep switch off hides the card, not the dial', (
    tester,
  ) async {
    await _prefs(db, {WellnessPrefs.keySleepShown: false});
    await _connected(db);
    await _watchNight(db);
    await _openTab(tester, db);
    expect(find.byKey(_card), findsNothing);
    expect(_dialValue(tester), '89');
  });

  testWidgets('the scores off: the card keeps the times, no number', (
    tester,
  ) async {
    await _prefs(db, {WellnessPrefs.keyScores: false});
    await _connected(db);
    await _watchNight(db);
    await _openTab(tester, db);
    expect(find.byKey(_dial), findsNothing);
    expect(find.byKey(_card), findsOneWidget);
    await tapOn(tester, find.byKey(_card));
    expect(find.text('89'), findsNothing);
    expect(find.byKey(const Key('sleep_contributors')), findsNothing);
  });

  testWidgets('Wellness off: no tab, so no Sleep', (tester) async {
    await _connected(db);
    await _watchNight(db);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    expect(
      find.descendant(
        of: find.byType(FloatingTabBar),
        matching: find.text('Wellness'),
      ),
      findsNothing,
    );
    expect(find.byKey(_card), findsNothing);
  });
}
