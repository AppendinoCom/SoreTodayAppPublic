import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/domain/stats/activity.dart';
import 'package:soretoday/domain/stats/activity_year.dart';
import 'package:soretoday/domain/stats/periods.dart';
import 'package:soretoday/features/history/history_workout_card.dart';
import 'package:soretoday/features/history/history_workout_screen.dart';
import 'package:soretoday/features/history/insights/activity_screen.dart';

import '../../support/insight_history.dart';
import '../../support/test_database.dart';
import '../../support/training_app.dart';
import '../../support/under_bars.dart';

void main() {
  late AppDatabase db;

  setUp(() async {
    db = testDatabase();
    await seedInsightHistory(db);
  });
  tearDown(() => db.close());

  final log = ActivityLog.of(insightWorkouts());

  Future<void> openActivity(WidgetTester tester) async {
    await pumpTrainingApp(tester, db);
    await openProgressGroup(tester, 'cardio');
    await tester.tap(find.byKey(const Key('activity_card')));
    await tester.pumpAndSettle();
    expect(find.byType(ActivityScreen), findsOneWidget);
  }

  String tileValue(WidgetTester tester, String key) => tester
      .widgetList<Text>(
        find.descendant(of: find.byKey(Key(key)), matching: find.byType(Text)),
      )
      .map((text) => text.data)
      .join(' / ');

  /// Taps [day] on the map, whose weeks start on [firstWeekday].
  Future<void> tapDay(
    WidgetTester tester,
    DateTime day, {
    required int firstWeekday,
  }) async {
    final year = activityYearOf(
      log,
      year: day.year,
      now: trainingNow,
      firstWeekday: firstWeekday,
    );
    final week = weekStartOf(day, firstWeekday: firstWeekday);
    final column = year.weekStarts.indexOf(week);
    final row = daysBetween(week, day);
    final map = tester.getRect(find.byKey(const Key('activity_heatmap')));
    await tester.tapAt(
      map.topLeft + Offset(column * 22.0 + 9, 18 + row * 22.0 + 9),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the activity map shows this year from the Progress view and '
      'opens the workouts of a day', (tester) async {
    await openActivity(tester);
    final y2026 = activityYearOf(
      log,
      year: 2026,
      now: trainingNow,
      firstWeekday: DateTime.sunday,
    );
    expect(find.text('2026'), findsOneWidget);
    expect(
      tileValue(tester, 'activity_workouts'),
      contains('${y2026.workouts}'),
    );
    expect(y2026.workouts, greaterThan(100));
    expect(
      tileValue(tester, 'activity_current_run'),
      'CURRENT RUN / ${currentWeekRun(log, now: trainingNow, firstWeekday: DateTime.sunday)} / weeks in a row',
    );
    expect(
      tileValue(tester, 'activity_longest_run'),
      contains('${y2026.longestRun}'),
    );
    // Monday, Wednesday and Friday are named, also with Sunday weeks.
    final map = find.byKey(const Key('activity_map'));
    for (final (name, count) in [('M', 1), ('W', 1), ('F', 1), ('S', 0)]) {
      expect(
        find.descendant(of: map, matching: find.text(name)),
        findsNWidgets(count),
        reason: name,
      );
    }
    expect(
      find.text('Tap a day on the map to see its workouts.'),
      findsOneWidget,
    );

    // The workout begun and left empty does not make a training day.
    await tapDay(tester, DateTime(2026, 11, 22), firstWeekday: DateTime.sunday);
    expect(find.byType(HistoryWorkoutCard), findsNothing);

    await tapDay(tester, DateTime(2026, 12, 4), firstWeekday: DateTime.sunday);
    expect(find.textContaining('Friday, December 4'), findsOneWidget);
    expect(find.byType(HistoryWorkoutCard), findsOneWidget);
    await revealClear(tester, find.byType(HistoryWorkoutCard));
    await tester.tap(find.byType(HistoryWorkoutCard));
    await tester.pumpAndSettle();
    expect(find.byType(HistoryWorkoutScreen), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('the year before is a tap back, and no further than the '
      'first workout', (tester) async {
    await openActivity(tester);
    IconButton button(String key) =>
        tester.widget<IconButton>(find.byKey(Key(key)));
    expect(button('activity_newer').onPressed, isNull);

    await tester.tap(find.byKey(const Key('activity_older')));
    await tester.pumpAndSettle();
    final y2025 = activityYearOf(
      log,
      year: 2025,
      now: trainingNow,
      firstWeekday: DateTime.sunday,
    );
    expect(find.text('2025'), findsOneWidget);
    expect(
      tileValue(tester, 'activity_days'),
      contains('${y2025.trainingDays}'),
    );
    expect(find.byKey(const Key('activity_current_run')), findsNothing);
    // A tile without a line under its number is as tall as its neighbour.
    expect(
      tester.getSize(find.byKey(const Key('activity_days'))).height,
      tester.getSize(find.byKey(const Key('activity_longest_run'))).height,
    );
    expect(button('activity_older').onPressed, isNull);

    // A past year opens on January; June holds the first workouts.
    final map = tester.getRect(find.byKey(const Key('activity_heatmap')));
    await tester.timedDragFrom(
      Offset(300, map.center.dy),
      const Offset(-400, 0),
      const Duration(seconds: 1),
    );
    await tester.pumpAndSettle();
    await tapDay(tester, DateTime(2025, 6, 2), firstWeekday: DateTime.sunday);
    expect(find.textContaining('Monday, June 2'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('in the dark theme nothing overflows', (tester) async {
    await SettingsRepository(db)
        .put(AppPrefs.keyThemeMode, AppThemeMode.dark.name);
    await openActivity(tester);
    expect(find.text('Activity'), findsOneWidget);
    expect(find.text('Shaded by work sets'), findsOneWidget);
    final y2026 = activityYearOf(
      log,
      year: 2026,
      now: trainingNow,
      firstWeekday: DateTime.sunday,
    );
    expect(
      tileValue(tester, 'activity_longest_run'),
      'LONGEST RUN / ${y2026.longestRun} / weeks in a row',
    );
    await tapDay(tester, DateTime(2026, 12, 2), firstWeekday: DateTime.sunday);
    expect(find.textContaining('Wednesday, December 2'), findsOneWidget);
    expect(find.textContaining('7 work sets'), findsOneWidget);
    await closeApp(tester);
  });
}
