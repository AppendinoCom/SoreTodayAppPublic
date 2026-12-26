import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/model/workout.dart';
import 'package:soretoday/domain/stats/exercise_history_filter.dart';
import 'package:soretoday/domain/stats/exercise_sessions.dart';

ExerciseSession _session(
  String id,
  int day, {
  String? program,
  int? cycle,
  int? week,
}) => ExerciseSession(
  workoutId: id,
  at: DateTime.utc(2026, 11, day),
  sets: const [],
  position: program == null
      ? null
      : ProgramPosition(
          programId: program,
          cycle: cycle!,
          weekNumber: week!,
          dayId: 'd1',
        ),
);

final _history = [
  _session('a', 1, program: 'p', cycle: 1, week: 1),
  _session('b', 3, program: 'p', cycle: 1, week: 2),
  _session('c', 5),
  _session('d', 8, program: 'p', cycle: 2, week: 1),
  _session('e', 10, program: 'q', cycle: 1, week: 3),
  _session('f', 12, program: 'p', cycle: 2, week: 2),
];

List<String> _ids(HistoryFilter filter) => [
  for (final session in filterHistory(_history, filter)) session.workoutId,
];

void main() {
  const p1 = (programId: 'p', cycle: 1);
  const p2 = (programId: 'p', cycle: 2);
  const q1 = (programId: 'q', cycle: 1);

  test('all workouts are shown until a filter is chosen', () {
    expect(_ids(const HistoryFilter.all()), ['a', 'b', 'c', 'd', 'e', 'f']);
    expect(const HistoryFilter.all().isActive, isFalse);
  });

  test('a program cycle shows its workouts, a week of it fewer', () {
    expect(_ids(const HistoryFilter.cycle(p1)), ['a', 'b']);
    expect(_ids(const HistoryFilter.cycle(p1, week: 2)), ['b']);
    expect(_ids(const HistoryFilter.cycle(p2, week: 1)), ['d']);
    // The same cycle number of another program is another cycle.
    expect(_ids(const HistoryFilter.cycle(q1)), ['e']);
  });

  test('workouts outside a program have a filter of their own', () {
    expect(_ids(const HistoryFilter.outsidePrograms()), ['c']);
  });

  test('the options are the cycles trained, the last one first, with their '
      'weeks', () {
    final options = HistoryFilterOptions.of(_history);
    expect(options.cycles, [p2, q1, p1]);
    expect(options.weeksOf(p1), [1, 2]);
    expect(options.weeksOf(q1), [3]);
    expect(options.hasOutside, isTrue);
    expect(options.canNarrow, isTrue);
  });

  test('a history of one week of one cycle has nothing to narrow', () {
    final options = HistoryFilterOptions.of([_history.first]);
    expect(options.canNarrow, isFalse);
    expect(HistoryFilterOptions.of([_history[2]]).canNarrow, isFalse);
    expect(HistoryFilterOptions.of(_history.take(2)).canNarrow, isTrue);
  });

  test('a filter falls back when the history no longer has what it names', () {
    final options = HistoryFilterOptions.of(_history.take(2));
    expect(
      options.fit(const HistoryFilter.cycle(p2)),
      const HistoryFilter.all(),
    );
    expect(
      options.fit(const HistoryFilter.cycle(p1, week: 5)),
      const HistoryFilter.cycle(p1),
    );
    expect(
      options.fit(const HistoryFilter.cycle(p1, week: 2)),
      const HistoryFilter.cycle(p1, week: 2),
    );
    expect(
      options.fit(const HistoryFilter.outsidePrograms()),
      const HistoryFilter.all(),
    );
  });
}
