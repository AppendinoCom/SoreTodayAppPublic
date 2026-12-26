import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/cardio/cardio_session.dart';
import 'package:soretoday/domain/today/today_outlook.dart';
import 'package:soretoday/domain/today/upcoming_sources.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/week_planner/planned_session.dart';

/// Tuesday 15 December 2026.
final _tue = CalendarDay(2026, 12, 15);

PlannedSession _own(
  String id,
  CalendarDay day, {
  bool done = false,
  bool skipped = false,
}) => PlannedSession(
  id: id,
  day: day,
  kind: PlannedKind.cardio,
  minutes: 35,
  fixed: true,
  activity: ActivityPlan(type: ActivityType.run, done: done, skipped: skipped),
  cardio: const CardioItem(
    type: CardioSessionType.easy,
    modality: CardioModality.rowing,
  ),
);

/// The lifter's own activities count with no week plan accepted: rowing
/// they put on today is today's cardio next to the program.
void main() {
  test('own items join the program view, today and after', () {
    final own = plannedWeekView(
      [_own('today', _tue), _own('sat', _tue.addDays(4))],
      _tue,
      isMissed: (_) => false,
    );
    final program = PlanView(
      today: [Upcoming(kind: PlannedKind.strength, day: _tue)],
    );
    final view = withOwnItems(program, own);
    expect(view.today.map((u) => u.kind), [
      PlannedKind.strength,
      PlannedKind.cardio,
    ]);
    expect(view.upcoming.single.planned?.id, 'sat');

    final outlook = todayOutlook(today: _tue, plannedToday: view.today);
    expect(outlook.status, TodayStatus.planned);
    expect(
      outlook.remaining.where((u) => u.kind == PlannedKind.cardio),
      hasLength(1),
    );
  });

  test('an item ticked off or skipped is no longer planned', () {
    final view = plannedWeekView(
      [
        _own('done', _tue, done: true),
        _own('skipped', _tue, skipped: true),
        _own('open', _tue),
        _own('later', _tue.addDays(1), skipped: true),
        _own('sat', _tue.addDays(4)),
      ],
      _tue,
      isMissed: (_) => false,
    );
    expect(view.today.map((u) => u.planned?.id), ['open']);
    expect(view.upcoming.map((u) => u.planned?.id), ['sat']);
  });

  test('with nothing of their own the program view stays as it is', () {
    const program = PlanView();
    expect(identical(withOwnItems(program, const PlanView()), program), true);
  });
}
