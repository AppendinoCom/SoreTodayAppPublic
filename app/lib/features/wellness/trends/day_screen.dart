import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../data/health/health_providers.dart';
import '../../../data/prefs_provider.dart';
import '../../../data/wellness/wellness_providers.dart';
import '../../../domain/week_plan/calendar_day.dart';
import '../../../domain/wellness/strain.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../l10n/plan_texts_delegate.dart';
import '../../common/glass/glass.dart';
import '../../common/stats/stats_widgets.dart';
import '../check_in/check_in_cards.dart';
import '../readiness/readiness_providers.dart';
import '../sleep/sleep_card.dart';
import '../sleep/sleep_providers.dart';
import '../wellness_providers.dart';
import '../wellness_scores.dart';
import '../wellness_text.dart';
import '../wellness_view.dart';

/// A past day on the Wellness tab of Wellness focus (docs/APP_FOCUS.md
/// W2): the day's pager view of the dials tab as a pushed page. The three
/// dials as they stood, the check-in (*Add check-in* for a day without
/// one, the only thing the trends ask for), Sleep and the day's activity.
class WellnessDayScreen extends ConsumerStatefulWidget {
  const WellnessDayScreen({required this.day, super.key});

  final CalendarDay day;

  @override
  ConsumerState<WellnessDayScreen> createState() => _WellnessDayScreenState();
}

class _WellnessDayScreenState extends ConsumerState<WellnessDayScreen> {
  @override
  void initState() {
    super.initState();
    // The check-in card and the pages opened from here show this day.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final choice = ref.read(wellnessDayChoiceProvider.notifier);
      if (ref.read(wellnessShownDayProvider) != widget.day) {
        choice.select(widget.day);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final day = widget.day;
    final date = DateFormat.MMMMEEEEd(l10n.localeName).format(day.at(12, 0));
    final shown = ref.watch(wellnessShownDayProvider) == day;
    final sleep = ref.watch(sleepDayProvider(day));
    final sleepOn = ref.watch(prefsProvider).value?.wellness.sleepShown ?? true;
    return PageScaffold(
      extendBodyBehindAppBar: true,
      appBar: const GlassAppBar(),
      body: Builder(
        builder: (context) => ListView(
          key: const Key('wellness_day_page'),
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 28).underBars(context),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 4, 4, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(date, style: AppText.screenTitle.copyWith(color: c.tx)),
                  Text(
                    l10n.wtrDaySubtitle,
                    style: AppText.bodySm.copyWith(color: c.mu),
                  ),
                ],
              ),
            ),
            for (final card in [
              _DayDials(day: day),
              // Until this day is the one shown, the card would ask for
              // another.
              if (shown) const TabCheckInCard(),
              if (sleepOn && sleep.night != null)
                SleepCard(sleep: sleep, isToday: false),
              _DayActivity(day: day),
            ])
              Padding(padding: const EdgeInsets.only(bottom: 12), child: card),
          ],
        ),
      ),
    );
  }
}

/// The dials as they stood on [day], as the dials tab draws them.
class _DayDials extends ConsumerWidget {
  const _DayDials({required this.day});

  final CalendarDay day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final on = ref.watch(prefsProvider).value?.wellness;
    if (on == null) return const SizedBox.shrink();
    final days = ref.watch(wellnessDaysProvider).value ?? const [];
    final scores = scoresViewOf(
      connected: ref.watch(healthEnabledProvider).value ?? false,
      asked: ref.watch(wellnessAccessAskedProvider).value ?? true,
      day: days.firstWhereOrNull((d) => d.day == day),
      baselines: ref.watch(wellnessBaselinesProvider).value ?? const {},
    );
    final sleep = ref.watch(sleepDayProvider(day));
    final readiness = ref.watch(readinessViewProvider(day));
    final showScores =
        on.scores &&
        (scores.state != ScoresState.notConnected ||
            sleep.night != null ||
            readiness.readiness != null);
    final strain = on.trainingLoadShown
        ? dayStrainOf(ref.watch(dayLoadsProvider), day)
        : null;
    if (!showScores && strain == null) return const SizedBox.shrink();
    return WellnessDialsCard(
      key: const Key('wellness_day_dials'),
      scores: showScores ? scores : null,
      sleep: sleep,
      strain: strain,
      isToday: false,
      readiness: showScores ? readiness : null,
    );
  }
}

/// Steps, active energy and the sessions of [day]; nothing without any.
class _DayActivity extends ConsumerWidget {
  const _DayActivity({required this.day});

  final CalendarDay day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final days = ref.watch(wellnessDaysProvider).value ?? const [];
    final stored = days.firstWhereOrNull((d) => d.day == day);
    final sessions = ref.watch(sessionLoadsProvider(day));
    final number = NumberFormat.decimalPattern(l10n.localeName);
    final facts = [
      if (stored?.steps case final steps? when steps > 0)
        l10n.wtrSteps(number.format(steps)),
      if (stored?.activeEnergy case final kcal? when kcal > 0)
        l10n.wtrKcal(number.format(kcal.round())),
      for (final s in sessions)
        [
          l10n.routineName(s.workout.name ?? l10n.wlWorkout),
          if (s.workout.completedAt case final end?)
            durationText(l10n, end.difference(s.workout.startedAt).inMinutes),
        ].join(' · '),
    ];
    if (facts.isEmpty) return const SizedBox.shrink();
    return StatsCard(
      key: const Key('wellness_day_activity'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.wtrActivity,
            style: AppText.cardTitle.copyWith(color: c.tx),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 16,
            runSpacing: 4,
            children: [
              for (final fact in facts)
                Text(fact, style: AppText.secondary.copyWith(color: c.mu)),
            ],
          ),
        ],
      ),
    );
  }
}
