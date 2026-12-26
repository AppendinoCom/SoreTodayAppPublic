import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/week_plan/calendar_day.dart';
import '../domain/week_planner/planned_session.dart';
import 'planned_session_repository.dart';
import 'providers.dart';

final plannedSessionRepositoryProvider = Provider(
  (ref) => PlannedSessionRepository(
    ref.watch(databaseProvider),
    clock: ref.watch(clockProvider),
  ),
);

/// The items kept for this week, kept current as they change.
final storedWeekProvider = StreamProvider<List<PlannedSession>>((ref) async* {
  ref.watch(dataEpochProvider);
  final repository = ref.watch(plannedSessionRepositoryProvider);
  final clock = ref.watch(clockProvider);
  yield await repository.week(CalendarDay.of(clock()));
  await for (final _ in repository.changes()) {
    yield await repository.week(CalendarDay.of(clock()));
  }
});

/// The items kept for the week starting on the Monday given, kept
/// current as they change: any week, gone or still to come.
final storedWeekOfProvider = StreamProvider.autoDispose
    .family<List<PlannedSession>, CalendarDay>((ref, monday) async* {
      ref.watch(dataEpochProvider);
      final repository = ref.watch(plannedSessionRepositoryProvider);
      yield await repository.week(monday);
      await for (final _ in repository.changes()) {
        yield await repository.week(monday);
      }
    });

/// How far ahead [upcomingPlansProvider] reads: two weeks, as far as a
/// race makes the lifting lighter (`taperDays`).
const upcomingPlanDays = 14;

/// The items kept for the days after today, up to [upcomingPlanDays]
/// ahead (into the next week too), kept current as they change.
final upcomingPlansProvider = StreamProvider<List<PlannedSession>>((
  ref,
) async* {
  ref.watch(dataEpochProvider);
  final repository = ref.watch(plannedSessionRepositoryProvider);
  final clock = ref.watch(clockProvider);
  Future<List<PlannedSession>> read() {
    final today = CalendarDay.of(clock());
    return repository.between(
      today.addDays(1),
      today.addDays(upcomingPlanDays),
    );
  }

  yield await read();
  await for (final _ in repository.changes()) {
    yield await read();
  }
});
