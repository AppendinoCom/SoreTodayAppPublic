import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/health/health_providers.dart';
import '../../data/prefs_provider.dart';
import '../../domain/today/wellness_today.dart';
import '../shell/workout_in_progress_bar.dart';
import '../wellness/wellness.dart';
import 'day_summary_provider.dart';
import 'wellness_today_cards.dart';

/// Everything the choice of Wellness focus Today reads (docs/APP_FOCUS.md
/// 3.4), gathered from the settings, today's wellness day, the health
/// read state, the check-in, the activity and the workout left open.
final wellnessDayInputsProvider = Provider<DayInputs>((ref) {
  final prefs = ref.watch(prefsProvider).value?.wellness;
  final hero = ref.watch(dayHeroViewProvider);
  final week = ref.watch(wellnessWeekProvider);
  final activity = ref.watch(dayActivityProvider);
  return DayInputs(
    connected: ref.watch(healthEnabledProvider).value ?? false,
    checkInOn: prefs?.dailyCheckIn ?? false,
    // The hero is Today here: *Readiness on Today* does not hide it; only
    // the scores switch hides its numbers (APP_FOCUS.md, build decisions).
    scoresShown: prefs?.scores ?? true,
    hasScore: hero.hasScore,
    hadScoreBefore: hadNightBefore(week, hero.day),
    energyShown: prefs?.energyShown ?? true,
    hasEnergy: ref.watch(todayEnergyProvider) != null,
    tonightShown: prefs?.tonightShown ?? true,
    activityShown: prefs?.activityShown ?? true,
    activityToday:
        activity.hasMovement || !ref.watch(todaySummaryProvider).isEmpty,
    connectSnoozed: ref.watch(connectSnoozedProvider),
    workoutOpen: ref.watch(workoutInProgressIdProvider).value != null,
  );
});

/// Today in Wellness focus (3.2): the Day hero in one of its states, then
/// Energy, Tonight, Activity today, Body and This week, as
/// [dayCardsOf] picks them. Nothing here plans or starts a workout.
class WellnessTodayBody extends ConsumerWidget {
  const WellnessTodayBody({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inputs = ref.watch(wellnessDayInputsProvider);
    final cards = dayCardsOf(inputs);
    return Column(
      key: const Key('wellness_today'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final card in cards)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _card(ref, card, dayHeroOf(inputs)),
          ),
      ],
    );
  }

  Widget _card(WidgetRef ref, DayCard card, DayHero hero) => switch (card) {
    DayCard.openWorkout => const OpenWorkoutCard(),
    DayCard.hero => _hero(ref, hero),
    DayCard.connect => const ConnectDayCard(),
    DayCard.energy => switch (ref.watch(todayEnergyProvider)) {
      final energy? => EnergyCard(estimate: energy, withPlanned: false),
      null => const SizedBox.shrink(),
    },
    DayCard.tonight => const TonightCard(),
    DayCard.activity => const ActivityDayCard(),
    DayCard.body => const BodyDayCard(),
    DayCard.week => const WellnessWeekCard(),
  };

  Widget _hero(WidgetRef ref, DayHero hero) {
    final view = ref.watch(dayHeroViewProvider);
    return switch (hero) {
      DayHero.score => DayScoreHero(view: view),
      DayHero.noNight => NoNightHero(view: view),
      DayHero.firstMorning => FirstMorningHero(view: view),
      DayHero.setup => const SetupHero(),
      DayHero.hidden => const SizedBox.shrink(),
    };
  }
}
