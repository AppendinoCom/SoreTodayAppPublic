import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';

import '../../support/fake_health_store.dart';
import '../../support/free_app.dart';
import '../../support/test_database.dart';
import '../../support/training_app.dart';
import '../body_weight/body_harness.dart';
import 'readiness_harness.dart';

const _card = Key('today_readiness');
const _checkIn = Key('today_readiness_check_in');
const _checkInCard = Key('today_check_in');

String _text(WidgetTester tester, Key key) =>
    tester.widget<Text>(find.byKey(key)).data!;

void main() {
  late AppDatabase db;

  setUp(() async {
    db = testDatabase();
    await seedTraining(db);
  });
  tearDown(() => db.close());

  testWidgets('watch only: the number, its band and a line, no Check in', (
    tester,
  ) async {
    await wellnessOn(db);
    await watchNights(db);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    expect(find.byKey(_card), findsOneWidget);
    expect(find.text('READINESS'), findsOneWidget);
    expect(find.text('From your watch'), findsOneWidget);
    expect(_text(tester, const Key('today_readiness_band')), 'High');
    expect(find.byKey(_checkIn), findsNothing);
    expect(find.byKey(_checkInCard), findsNothing);
  });

  testWidgets('watch and an unanswered check-in: the number stays and '
      'Check in sits under it', (tester) async {
    await wellnessOn(db, checkIn: true);
    await watchNights(db);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    expect(find.byKey(_card), findsOneWidget);
    expect(find.text('From your watch'), findsOneWidget);
    expect(find.byKey(_checkIn), findsOneWidget);
    expect(find.byKey(_checkInCard), findsNothing);

    await tapOn(tester, find.byKey(_checkIn));
    expect(find.byKey(const Key('check_in_sheet')), findsOneWidget);
  });

  testWidgets('watch and the check-in answered: both, and no Check in', (
    tester,
  ) async {
    await wellnessOn(db, checkIn: true);
    await watchNights(db);
    await answerToday(db);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    expect(find.text('From your watch and your check-in'), findsOneWidget);
    expect(find.byKey(_checkIn), findsNothing);
  });

  testWidgets('check-in only: a number from the answers and the night', (
    tester,
  ) async {
    await wellnessOn(db, checkIn: true);
    await answerToday(db, soreness: 1, rested: 5, stress: 1);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    expect(find.byKey(_card), findsOneWidget);
    expect(find.text('From your check-in'), findsOneWidget);
  });

  testWidgets('a short history: the number says it is still learning', (
    tester,
  ) async {
    await wellnessOn(db);
    await watchNights(db, nights: 10);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    expect(find.byKey(_card), findsOneWidget);
    expect(find.text('Learning your normal'), findsOneWidget);
  });

  testWidgets('no data: no card', (tester) async {
    await wellnessOn(db);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    expect(find.byKey(_card), findsNothing);
  });

  testWidgets('Readiness on Today off: the check-in card stands alone', (
    tester,
  ) async {
    await wellnessOn(
      db,
      checkIn: true,
      more: {WellnessPrefs.keyReadinessOnToday: false},
    );
    await watchNights(db);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    expect(find.byKey(_card), findsNothing);
    expect(find.byKey(_checkInCard), findsOneWidget);
  });

  testWidgets('the scores off: no number on Today', (tester) async {
    await wellnessOn(db, more: {WellnessPrefs.keyScores: false});
    await watchNights(db);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    expect(find.byKey(_card), findsNothing);
  });

  testWidgets('Wellness off: no card', (tester) async {
    await watchNights(db);
    await setPrefs(db, {WellnessPrefs.keyEnabled: false});
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    expect(find.byKey(_card), findsNothing);
  });

  testWidgets('a tap opens the Readiness page with parts, warnings and '
      'history', (tester) async {
    await wellnessOn(db, checkIn: true);
    await watchNights(db);
    await answerToday(db);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    await tapOn(tester, find.byKey(_card));
    expect(find.byKey(const Key('readiness_list')), findsOneWidget);
    expect(find.byKey(const Key('readiness_score')), findsOneWidget);
    for (final part in ['hrv', 'nightHr', 'sleep', 'body']) {
      expect(
        find.byKey(Key('readiness_part_$part')),
        findsOneWidget,
        reason: part,
      );
    }
    expect(find.byKey(const Key('readiness_total')), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const Key('readiness_history')),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.byKey(const Key('readiness_warnings_none')), findsOneWidget);
    expect(find.byKey(const Key('readiness_history')), findsOneWidget);

    await tapOn(tester, find.byKey(const Key('readiness_info')));
    expect(find.byType(AlertDialog), findsOneWidget);
  });

  testWidgets('without HRV the part is left out with its reason', (
    tester,
  ) async {
    await wellnessOn(db, checkIn: true);
    await answerToday(db);
    await pumpBodyApp(tester, db, health: FakeHealthStore());
    await tapOn(tester, find.byKey(_card));
    expect(find.byKey(const Key('readiness_part_body')), findsOneWidget);
    expect(find.byKey(const Key('readiness_left_out_hrv')), findsOneWidget);
  });
}
