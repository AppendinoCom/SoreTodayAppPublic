import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/week_plan/calendar_day.dart';
import '../../domain/wellness/check_in.dart';
import '../providers.dart';
import 'check_in_repository.dart';

export 'check_in_repository.dart' show checkInRepositoryProvider;

/// The stored check-ins, oldest first, kept current. They stay with
/// Wellness or the check-in off: they are the lifter's history.
final checkInsProvider = StreamProvider<List<CheckIn>>((ref) async* {
  ref.watch(dataEpochProvider);
  final checkIns = ref.watch(checkInRepositoryProvider);
  yield await checkIns.all();
  await for (final _ in checkIns.changes()) {
    yield await checkIns.all();
  }
});

/// The check-in of a day; `null` without one (or while loading).
final checkInOfProvider = Provider.family<CheckIn?, CalendarDay>(
  (ref, day) => (ref.watch(checkInsProvider).value ?? const <CheckIn>[])
      .firstWhereOrNull((checkIn) => checkIn.day == day),
);
