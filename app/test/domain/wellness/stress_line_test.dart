import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/week_plan/calendar_day.dart';
import 'package:soretoday/domain/wellness/check_in.dart';
import 'package:soretoday/domain/wellness/stress_line.dart';

// The stress line of docs/WELLNESS.md §7.1.

final _today = CalendarDay(2026, 12, 15);

CheckIn _checkIn(CalendarDay day, int stress) => CheckIn(
  day: day,
  soreness: 2,
  rested: 4,
  stress: stress,
  answeredAt: day.at(8, 0),
);

void main() {
  test('14 days ending on the day, oldest first, gaps where unanswered', () {
    final line = stressLineOf({
      _today: _checkIn(_today, 2),
      _today.addDays(-2): _checkIn(_today.addDays(-2), 4),
      _today.addDays(-13): _checkIn(_today.addDays(-13), 1),
      // Outside the window.
      _today.addDays(-14): _checkIn(_today.addDays(-14), 5),
      _today.addDays(1): _checkIn(_today.addDays(1), 5),
    }, _today);
    expect(line.answers, hasLength(14));
    expect(line.start, _today.addDays(-13));
    expect(line.answers.first, 1);
    expect(line.answers[11], 4);
    expect(line.answers[12], isNull);
    expect(line.answers.last, 2);
    expect(line.answered, 3);
    expect(line.average, closeTo(7 / 3, 1e-9));
  });

  test('the board line averages 2.4', () {
    const board = [2, 3, 2, 2, 4, 3, 2, 2, 3, 2, 1, 2, 3, 2];
    final line = stressLineOf({
      for (var i = 0; i < board.length; i++)
        _today.addDays(i - 13): _checkIn(_today.addDays(i - 13), board[i]),
    }, _today);
    expect(line.answers, board);
    expect(line.average!.toStringAsFixed(1), '2.4');
  });

  test('no answers: no average', () {
    final line = stressLineOf(const {}, _today);
    expect(line.answered, 0);
    expect(line.average, isNull);
  });
}
