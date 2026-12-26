import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/today/today_outlook.dart';
import 'package:soretoday/domain/week_planner/planned_session.dart';
import 'package:soretoday/features/today/today_text.dart';
import 'package:soretoday/l10n/generated/app_localizations.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  String title(String name, {int? week = 1, int? day = 2}) => upcomingTitle(
    l10n,
    Upcoming(
      kind: PlannedKind.strength,
      spot: ProgramSpot(dayName: name, week: week, dayNumber: day),
    ),
  );

  test('the missed line says the day once', () {
    expect(
      l10n.tsMissedYesterday(title('Day 2: Upper')),
      'Missed yesterday: Week 1 · Day 2 · Upper',
    );
  });

  test('a name of its own keeps the day number before it', () {
    expect(title('Upper A'), 'Week 1 · Day 2 · Upper A');
    expect(title('Push', week: null), 'Day 2 · Push');
  });

  test('a name that is only the day is not repeated', () {
    expect(title('Day 2'), 'Week 1 · Day 2');
    expect(title('Day 2', week: null), 'Day 2');
  });

  test('a program without day numbers shows the name', () {
    expect(title('Upper', day: null), 'Upper');
  });
}
