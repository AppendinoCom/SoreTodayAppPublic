import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/planned_session_repository.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/domain/cardio/cardio_prefs.dart';
import 'package:soretoday/domain/generator/conditioning.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/week_planner/planned_session.dart';
import 'package:soretoday/domain/week_planner/planner_input.dart';
import 'package:soretoday/features/generate/generate_controller.dart';
import 'package:soretoday/features/generate/generate_screen.dart';
import 'package:soretoday/features/week_planner/week_planner.dart';

import '../../support/choices.dart';
import '../../support/fitbod_app.dart';
import '../../support/reveal.dart';
import '../../support/test_database.dart';
import '../../support/training_app.dart';

/// Saturday 5 December 2026 ([trainingNow]) and the Sunday after it.
final _saturday = CalendarDay(2026, 12, 5);
final _sunday = CalendarDay(2026, 12, 6);

String dayLong(CalendarDay day) =>
    day == _saturday ? 'Saturday 5 Dec' : 'Sunday 6 Dec';

Future<void> _tap(WidgetTester tester, String key) async {
  final target = find.byKey(ValueKey(key));
  await reveal(tester, target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

void main() {
  late AppDatabase db;

  setUp(() async {
    db = testDatabase();
    await seedTraining(db);
    await seedGymLibrary(db);
    await seedGyms(db, [homeGym, bigGym], active: bigGym);
  });
  tearDown(() => db.close());

  Future<List<PlannedSession>> stored() =>
      PlannedSessionRepository(db).week(_saturday);

  testWidgets('the week is set up from Today in a few taps and accepted', (
    tester,
  ) async {
    await pumpFitbodApp(tester, db);
    // Today invites; the week screen welcomes.
    await _tap(tester, 'wp_invite');
    expect(find.byType(PlannedWeekScreen), findsOneWidget);
    expect(find.byKey(const ValueKey('wp_welcome')), findsOneWidget);

    await _tap(tester, 'wp_welcome_start');
    if (find.byKey(const ValueKey('wp_goal')).evaluate().isNotEmpty) {
      await _tap(tester, 'wp_goal');
      await tester.tap(find.text('Lose fat'));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel(RegExp('Lose fat')), findsOneWidget);
      await stepTo(tester, 'wp_days', '3');
    }
    expect(find.byKey(const ValueKey('wp_cardio')), findsNothing);
    await _tap(tester, 'wp_setup_done');
    final settings = await SettingsRepository(db).all();
    expect(settings[PlannerSettings.settingsKey], isNotNull);

    // The proposal: the rest of this week, shown before it is kept.
    expect(find.byKey(const ValueKey('wp_totals')), findsOneWidget);
    expect(find.byKey(ValueKey('wp_day_${_saturday.toIso()}')), findsOne);
    expect(await stored(), isEmpty);
    await _tap(tester, 'wp_accept');
    final kept = await stored();
    expect(kept, isNotEmpty);
    expect(kept.every((s) => !s.day.isBefore(_saturday)), isTrue);
    expect(find.byKey(const ValueKey('wp_accept')), findsNothing);
    expect(find.byKey(const ValueKey('wp_regenerate')), findsOneWidget);

    // Back on Today: the week planned, in the strip under today's card.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('week_strip_totals')), findsOneWidget);
    expect(find.byKey(const ValueKey('wp_invite')), findsNothing);
    await closeApp(tester);
  });

  testWidgets('a day is changed: an item moved and removed; changing the '
      'proposal keeps it as the plan', (tester) async {
    await SettingsRepository(db)
        .put(PlannerSettings.settingsKey, const PlannerSettings().toJson());
    // One standalone session of 30 minutes, nothing after lifting.
    await SettingsRepository(db).put(
      cardioPrefsKey,
      const CardioPrefs(
        weeklyMinutes: 30,
        afterLifting: CardioShape(on: false, minutes: 10),
        standalone: CardioShape(on: true, minutes: 30),
      ).toJson(),
    );
    await pumpFitbodApp(tester, db);
    await _tap(tester, 'wp_today_open');
    final container = ProviderScope.containerOf(
      tester.element(find.byType(PlannedWeekScreen)),
    );
    final cardio = container
        .read(plannedWeekProvider)!
        .proposal
        .firstWhere((s) => s.kind == PlannedKind.cardio);
    final other = cardio.day == _sunday ? _saturday : _sunday;
    expect(await stored(), isEmpty);

    // Moved without accepting first: the week is kept with the move.
    await _tap(tester, 'wp_day_${cardio.day.toIso()}');
    expect(find.byKey(const ValueKey('wp_day_sheet')), findsOneWidget);
    await _tap(tester, 'wp_move_${cardio.id}');
    await tester.tap(find.text(dayLong(other)).last);
    await tester.pumpAndSettle();
    final kept = await stored();
    final moved = kept.singleWhere((s) => s.kind == PlannedKind.cardio);
    expect(moved.day, other);
    expect(moved.id, isNot(cardio.id), reason: 'an id of its own once kept');
    expect(find.byKey(const ValueKey('wp_accept')), findsNothing);

    // Then taken out of the plan.
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    await _tap(tester, 'wp_day_${other.toIso()}');
    await _tap(tester, 'wp_remove_${moved.id}');
    expect((await stored()).where((s) => s.id == moved.id), isEmpty);
    await closeApp(tester);
  });

  testWidgets('a Smart workout takes the cardio block the lifter picks', (
    tester,
  ) async {
    await pumpFitbodApp(tester, db);
    await pushRoute(tester, '/generate?focus=upper');
    final container = ProviderScope.containerOf(
      tester.element(find.byType(GenerateScreen)),
    );
    await _tap(tester, 'gen_cardio_add');
    await _tap(tester, 'gen_cardio_zone2');
    final block = container.read(generateProvider)!.workout.conditioning;
    expect(block?.placement, CardioBlockPlacement.zone2);
    await closeApp(tester);
  });
}
