import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/stats/strength_trend.dart';

ExerciseTrend _trend(String id, double before, double after, int sessions) =>
    ExerciseTrend(
      exerciseId: id,
      earlier: BestSet(
        weight: before,
        reps: 1,
        estimate: before,
        at: DateTime(2026),
      ),
      recent: BestSet(
        weight: after,
        reps: 1,
        estimate: after,
        at: DateTime(2026),
      ),
      sessions: sessions,
      countsRir: false,
    );

void main() {
  test('key lifts are the ones done most', () {
    final lifts = keyLifts([
      _trend('a', 100, 100, 3),
      _trend('b', 50, 50, 8),
      _trend('c', 80, 80, 8),
    ], count: 2);
    expect(lifts.map((l) => l.exerciseId), ['c', 'b']);
  });

  test('strength is kept unless the middle lift lost more than 3 %', () {
    expect(strengthKept([]), isNull);
    expect(
      strengthKept([
        _trend('a', 100, 98, 4),
        _trend('b', 100, 90, 4),
        _trend('c', 100, 101, 4),
      ]),
      isTrue,
    );
    expect(
      strengthKept([_trend('a', 100, 95, 4), _trend('b', 100, 96, 4)]),
      isFalse,
    );
  });

  test('the direction has a dead band for noise', () {
    expect(_trend('a', 100, 101.9, 3).direction, StrengthDirection.flat);
    expect(_trend('a', 100, 102, 3).direction, StrengthDirection.up);
    expect(_trend('a', 100, 97.1, 3).direction, StrengthDirection.flat);
    expect(_trend('a', 100, 97, 3).direction, StrengthDirection.down);
  });
}
