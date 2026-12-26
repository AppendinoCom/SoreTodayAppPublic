import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/health/health_providers.dart';
import '../../data/prefs_provider.dart';
import '../../domain/settings/app_prefs.dart';
import '../../data/wellness/wellness_providers.dart';
import '../../domain/wellness/strain.dart';
import '../../domain/wellness/training_load.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/glass/glass.dart';
import '../common/recovery/recovery_card.dart';
import '../common/tab_header.dart';
import '../../domain/wellness/check_in_prompt.dart';
import '../../domain/wellness/biomarker_tile.dart';
import 'age/age_card.dart';
import 'age/age_providers.dart';
import 'biomarkers/biomarker_providers.dart';
import 'biomarkers/biomarkers_section.dart';
import 'check_in/check_in_cards.dart';
import 'check_in/check_in_providers.dart';
import 'energy/energy_card.dart';
import 'energy/energy_providers.dart';
import 'readiness/readiness_providers.dart';
import 'readiness/readiness_text.dart';
import 'sleep/sleep_card.dart';
import 'sleep/sleep_providers.dart';
import 'training_load_card.dart';
import 'trends/trends_screen.dart';
import 'wellness_day_strip.dart';
import 'wellness_providers.dart';
import 'wellness_scores.dart';
import 'wellness_view.dart';

/// The Wellness tab (docs/WELLNESS.md §5.2): the day and its pager, the
/// dials, the check-in, Sleep, training load, muscle recovery and the
/// Energy, the stress line, the biomarkers and the biological age. Each
/// card the lifter switched off in Profile → Wellness is left out, and so
/// is each without data. In Wellness focus the tab is the trends and
/// history instead (docs/APP_FOCUS.md part 4).
class WellnessScreen extends ConsumerWidget {
  const WellnessScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(prefsProvider).value?.focus == AppFocus.wellness) {
      return const WellnessTrendsScreen();
    }
    final l10n = AppLocalizations.of(context);
    final day = ref.watch(wellnessShownDayProvider);
    final date = DateFormat.MMMMEEEEd(l10n.localeName).format(day.at(12, 0));
    return TabScaffold.collapsing(
      title: l10n.tabWellness,
      body: ListView(
        key: const ValueKey('wellness_list'),
        padding: const EdgeInsets.only(bottom: 28).underBars(context),
        children: [
          TabHeader(title: l10n.tabWellness, overline: date),
          const WellnessDayStrip(),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: _WellnessBody(),
          ),
        ],
      ),
    );
  }
}

class _WellnessBody extends ConsumerWidget {
  const _WellnessBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final prefs = ref.watch(prefsProvider).value;
    if (prefs == null) return const SizedBox.shrink();
    final on = prefs.wellness;
    final day = ref.watch(wellnessShownDayProvider);
    final isToday = day == ref.watch(wellnessTodayProvider);
    final loads = ref.watch(dayLoadsProvider);
    final days = ref.watch(wellnessDaysProvider).value ?? const [];
    final stored = days.firstWhereOrNull((d) => d.day == day);
    final scores = scoresViewOf(
      connected: ref.watch(healthEnabledProvider).value ?? false,
      asked: ref.watch(wellnessAccessAskedProvider).value ?? true,
      day: stored,
      baselines: ref.watch(wellnessBaselinesProvider).value ?? const {},
    );
    final connected = scores.state != ScoresState.notConnected;
    final sleep = ref.watch(sleepDayProvider(day));
    final readiness = ref.watch(readinessViewProvider(day));
    final strain = on.trainingLoadShown ? dayStrainOf(loads, day) : null;
    final load = trainingLoadOf(
      loads,
      day,
      logStart: ref.watch(logStartProvider),
    );
    final tiles = on.biomarkersShown
        ? ref.watch(biomarkerTilesProvider(day))
        : const <BiomarkerTile>[];
    // A night logged in the check-in scores Sleep without a health store,
    // and the check-in alone gives a Readiness.
    final showScores =
        on.scores &&
        (connected || sleep.night != null || readiness.readiness != null);
    final line = showScores ? readinessLineText(l10n, readiness) : null;
    final checkIn = ref.watch(tabCheckInCardProvider);
    final energy = ref.watch(energyCardProvider);
    final cards = <Widget>[
      if (showScores || strain != null)
        WellnessDialsCard(
          scores: showScores ? scores : null,
          sleep: sleep,
          strain: strain,
          isToday: isToday,
          readiness: showScores ? readiness : null,
        ),
      if (line != null) AdviceLine(text: line),
      if (on.scores && !connected) const ConnectWellnessCard(),
      if (showScores && scores.state == ScoresState.needsAccess)
        const AllowWellnessCard(),
      if (checkIn == CheckInCard.ask) const TabCheckInCard(),
      if (energy != null) EnergyCard(estimate: energy),
      if (on.sleepShown && sleep.night != null)
        SleepCard(sleep: sleep, isToday: isToday),
      if (on.trainingLoadShown)
        TrainingLoadCard(
          load: load,
          notRecovering: ref.watch(notRecoveringProvider(day)),
        ),
      if (on.muscleRecoveryShown) RecoveryCard(title: l10n.wlMuscleRecovery),
      if (checkIn == CheckInCard.answers) const TabCheckInCard(),
      if (tiles.isNotEmpty)
        BiomarkersSection(
          tiles: tiles,
          night: stored?.sleep,
          unit: prefs.weightUnit,
        ),
      if (on.biologicalAgeShown)
        BiologicalAgeCard(age: ref.watch(biologicalAgeProvider(day))),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final card in cards)
          Padding(padding: const EdgeInsets.only(bottom: 12), child: card),
      ],
    );
  }
}
