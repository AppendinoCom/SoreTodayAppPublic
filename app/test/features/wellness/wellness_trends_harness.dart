import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/data/db/app_database.dart';
import 'package:soretoday/data/wellness/check_in_repository.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/wellness/check_in.dart';
import 'package:soretoday/features/shell/floating_tab_bar.dart';

import '../../support/free_app.dart';
import 'readiness_harness.dart';

/// The Wellness tab of the tab bar.
Finder wellnessTab() => find.descendant(
  of: find.byType(FloatingTabBar),
  matching: find.text('Wellness'),
);

/// Opens the Wellness tab.
Future<void> openWellnessTab(WidgetTester tester) =>
    tapOn(tester, wellnessTab());

/// The rows of the trends, top to bottom, by their widget type or key.
List<String> trendRows(WidgetTester tester) {
  final column = tester.widget<Column>(
    find.byKey(const Key('wellness_trend_rows')),
  );
  String name(Widget widget) => switch (widget.key) {
    final ValueKey<String> key => key.value,
    _ => switch (widget) {
      Padding(:final child?) => name(child),
      Column(:final children) when children.length > 1 => name(children[1]),
      _ => widget.runtimeType.toString(),
    },
  };
  return [for (final child in column.children) name(child)];
}

/// A check-in of [back] days ago with a logged night, for a lifter
/// without a watch.
Future<void> checkInDaysAgo(
  AppDatabase db,
  int back, {
  int soreness = 2,
  int rested = 4,
  int stress = 2,
}) {
  final day = readinessToday.addDays(-back);
  return CheckInRepository(db).save(
    CheckIn(
      day: day,
      soreness: soreness,
      rested: rested,
      stress: stress,
      answeredAt: day.at(8, 0),
      bedtime: ClockTime(23, back.isEven ? 0 : 30),
      wakeTime: const ClockTime(7, 0),
      sleepQuality: 4,
    ),
  );
}

/// Yesterday in the training harness.
final CalendarDay trendYesterday = readinessToday.addDays(-1);
