import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/domain/library/muscles.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/domain/stats/muscle_volume.dart';
import 'package:soretoday/domain/stats/volume_period.dart';
import 'package:soretoday/features/common/recovery/body_shapes.dart';
import 'package:soretoday/features/history/history_workout_screen.dart';
import 'package:soretoday/features/history/insights/muscle_volume_screen.dart';
import 'package:soretoday/features/history/insights/volume_widgets.dart';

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

  final index = VolumeIndex.of(insightWorkouts());
  final exercises = {for (final e in insightExercises) e.id: e};

  MuscleVolume expected(VolumeRange range, int firstWeekday) => muscleVolumeOf(
    index,
    exercises,
    volumePeriodOf(range, now: trainingNow, firstWeekday: firstWeekday),
  );

  Future<void> openVolume(WidgetTester tester) async {
    await pumpTrainingApp(tester, db);
    await openProgressGroup(tester, 'strength');
    final card = find.byKey(const Key('muscle_volume_card'));
    await tester.scrollUntilVisible(
      card,
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(card);
    await tester.pumpAndSettle();
    expect(find.byType(MuscleVolumeScreen), findsOneWidget);
  }

  String row(WidgetTester tester, String muscle) => tester
      .widgetList<Text>(
        find.descendant(
          of: find.byKey(Key('volume_row_$muscle')),
          matching: find.byType(Text),
        ),
      )
      .map((text) => text.data)
      .join(' / ');

  Future<void> pick(WidgetTester tester, VolumeRange range) async {
    await tester.tap(find.byKey(Key('volume_range_${range.name}')));
    await tester.pumpAndSettle();
  }

  testWidgets('muscle volume lists this week\'s sets per muscle against '
      'last week, and the other periods', (tester) async {
    await openVolume(tester);
    final thisWeek = expected(VolumeRange.thisWeek, DateTime.sunday);
    final lastWeek = expected(VolumeRange.lastWeek, DateTime.sunday);
    expect(find.byKey(const Key('volume_figure_front')), findsOneWidget);
    expect(find.byKey(const Key('volume_figure_back')), findsOneWidget);
    for (final muscle in thisWeek.ranked) {
      final now = thisWeek.perWeek(muscle);
      final change = ((now - lastWeek.perWeek(muscle)) * 10).round() / 10;
      final sign = change == 0 ? '±' : (change > 0 ? '+' : '−');
      expect(
        row(tester, muscle),
        allOf(contains(formatSets(now, 'en')), contains(sign)),
        reason: muscle,
      );
    }
    // The plank has no muscles and adds nothing.
    expect(find.byKey(const Key('volume_row_Abs')), findsNothing);

    await pick(tester, VolumeRange.lastWeek);
    expect(
      row(tester, Muscle.quads),
      startsWith('Quads / ${formatSets(lastWeek.perWeek(Muscle.quads), 'en')}'),
    );

    await pick(tester, VolumeRange.fourWeeks);
    final four = expected(VolumeRange.fourWeeks, DateTime.sunday);
    expect(
      tester.widget<Text>(find.byKey(const Key('volume_period'))).data,
      'Nov 8 – Dec 5 · average per week',
    );
    expect(
      row(tester, Muscle.chest),
      startsWith('Chest / ${formatSets(four.perWeek(Muscle.chest), 'en')}'),
    );

    // A custom range starts from the period shown.
    await pick(tester, VolumeRange.custom);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(const Key('volume_period'))).data,
      'Nov 8 – Dec 5 · average per week',
    );
    await closeApp(tester);
  });

  testWidgets('a muscle tells which exercises and workouts fed it', (
    tester,
  ) async {
    await openVolume(tester);
    // The chest sits high on the front figure, right of the middle.
    final figure = find.byKey(const Key('volume_figure_front'));
    final box = tester.getRect(figure);
    final scale = box.width / bodyFigureSize.width;
    await tester.tapAt(box.topLeft + const Offset(59, 46) * scale);
    await tester.pumpAndSettle();
    final sheet = find.byKey(const Key('muscle_sources'));
    expect(sheet, findsOneWidget);
    expect(
      find.descendant(of: sheet, matching: find.text('Bench Press')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: sheet, matching: find.text('Barbell Row')),
      findsNothing,
    );
    // Monday 30 November and Friday 4 December pressed.
    expect(find.byKey(const Key('muscle_source_w2026-11-30')), findsOneWidget);
    await tester.tap(find.byKey(const Key('muscle_source_w2026-12-04')));
    await tester.pumpAndSettle();
    expect(find.byType(HistoryWorkoutScreen), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('in the dark theme the volume lays out without overflow', (
    tester,
  ) async {
    await SettingsRepository(db)
        .put(AppPrefs.keyThemeMode, AppThemeMode.dark.name);
    await openVolume(tester);
    expect(find.text('Muscle volume'), findsOneWidget);
    await pick(tester, VolumeRange.fourWeeks);
    expect(
      tester.widget<Text>(find.byKey(const Key('volume_period'))).data,
      endsWith('average per week'),
    );
    await scrollClear(
      tester,
      find.text('How sets are counted'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    final lats = find.byKey(const Key('volume_row_Lats'));
    await revealClear(tester, lats);
    await tester.pumpAndSettle();
    await tester.tap(lats);
    await tester.pumpAndSettle();
    final sheet = find.byKey(const Key('muscle_sources'));
    expect(
      find.descendant(of: sheet, matching: find.text('Exercises')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: sheet, matching: find.text('Barbell Row')),
      findsOneWidget,
    );
    await closeApp(tester);
  });
}
