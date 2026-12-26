import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/prefs_provider.dart';
import '../../../data/wellness/check_in_providers.dart';
import '../../../data/wellness/wellness_providers.dart';
import '../../../domain/settings/app_prefs.dart';
import '../../../domain/week_plan/calendar_day.dart';
import '../../../domain/wellness/check_in.dart';
import '../../../domain/wellness/check_in_prompt.dart';
import '../wellness_providers.dart';

/// The check-in card on Today (docs/WELLNESS.md §6.2): asking while
/// today's is unanswered; nothing once it is, or with the check-in off.
final todayCheckInCardProvider = Provider<CheckInCard>((ref) {
  final prefs = ref.watch(prefsProvider).value;
  // Until the answers are read, nothing rather than a card that goes.
  if (prefs == null || !ref.watch(checkInsProvider).hasValue) {
    return CheckInCard.none;
  }
  final today = ref.watch(wellnessTodayProvider);
  return todayCheckInCard(
    prefs.wellness,
    today,
    ref.watch(checkInOfProvider(today)),
  );
});

/// The check-in card on the Wellness tab for the day it shows.
final tabCheckInCardProvider = Provider<CheckInCard>((ref) {
  final prefs = ref.watch(prefsProvider).value;
  if (prefs == null || !ref.watch(checkInsProvider).hasValue) {
    return CheckInCard.none;
  }
  final day = ref.watch(wellnessShownDayProvider);
  return tabCheckInCard(
    prefs.wellness,
    day,
    ref.watch(wellnessTodayProvider),
    ref.watch(checkInOfProvider(day)),
  );
});

/// The extra questions of the sheet for [day]: the night only when the
/// health store has none.
final checkInQuestionsProvider = Provider.family<CheckInQuestions, CalendarDay>(
  (ref, day) {
    final days = ref.watch(wellnessDaysProvider).value ?? const [];
    return CheckInQuestions.of(days.firstWhereOrNull((d) => d.day == day));
  },
);

final checkInActionsProvider = Provider(CheckInActions.new);

/// What the check-in cards and sheet do.
class CheckInActions {
  CheckInActions(this._ref);

  final Ref _ref;

  /// Keeps [checkIn] as its day's, in place of any before.
  Future<void> save(CheckIn checkIn) =>
      _ref.read(checkInRepositoryProvider).save(checkIn);

  /// Puts the card away for [day] (*Not today*, *Leave empty*).
  Future<void> skip(CalendarDay day) async {
    final prefs = await _ref.read(prefsProvider.future);
    await _ref
        .read(prefsProvider.notifier)
        .set(
          WellnessPrefs.keyCheckInSkipped,
          skippedWith(prefs.wellness.checkInSkipped, day),
        );
  }
}
