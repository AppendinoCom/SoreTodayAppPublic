import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/wellness/baseline.dart';
import '../../domain/wellness/wellness_day.dart';
import '../../domain/week_plan/calendar_day.dart';
import '../providers.dart';
import 'wellness_repository.dart';

export '../health/health_providers.dart'
    show wellnessAccessAskedProvider, wellnessSyncProvider;
export 'wellness_repository.dart' show wellnessRepositoryProvider;

/// The stored wellness days, oldest first, kept current. Stored days stay
/// with the integration off: they are the lifter's history.
final wellnessDaysProvider = StreamProvider<List<WellnessDay>>((ref) async* {
  ref.watch(dataEpochProvider);
  final days = ref.watch(wellnessRepositoryProvider);
  yield await days.all();
  await for (final _ in days.changes()) {
    yield await days.all();
  }
});

/// Each signal's baseline for today, from the stored days
/// (docs/WELLNESS.md §1.5).
final wellnessBaselinesProvider = FutureProvider<Map<BaselineSignal, Baseline>>(
  (ref) async {
    final days = await ref.watch(wellnessDaysProvider.future);
    final today = CalendarDay.of(ref.watch(clockProvider)());
    return baselinesOf(days, today);
  },
);
