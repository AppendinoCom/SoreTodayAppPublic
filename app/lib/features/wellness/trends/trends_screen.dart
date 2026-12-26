import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../data/prefs_provider.dart';
import '../../../data/wellness/wellness_providers.dart';
import '../../../domain/settings/app_prefs.dart';
import '../../../domain/wellness/biomarker_trend.dart';
import '../../../domain/wellness/training_load.dart';
import '../../../domain/wellness/wellness_history.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/glass/glass.dart';
import '../../common/recovery/recovery_card.dart';
import '../../common/stats/stats_widgets.dart';
import '../../common/tab_header.dart';
import '../age/age_card.dart';
import '../age/age_providers.dart';
import '../biomarkers/biomarkers_section.dart';
import '../readiness/readiness_providers.dart';
import '../training_load_card.dart';
import '../wellness_providers.dart';
import 'past_days_card.dart';
import 'sleep_timing_card.dart';
import 'trend_cards.dart';
import 'trend_nav.dart';
import 'trend_providers.dart';
import 'trend_text.dart';

/// The Wellness tab in Wellness focus (docs/APP_FOCUS.md part 4, W1):
/// trends and history. A range picker pinned over Readiness and Sleep as
/// lines, Strain as bars, sleep timing, the check-in lines, the
/// biomarkers, Body, the training load, biological age and the past
/// Days. Today's dials, advice, check-in card and Energy are on Today;
/// nothing here asks for anything but a past day's check-in (W2).
class WellnessTrendsScreen extends ConsumerStatefulWidget {
  const WellnessTrendsScreen({super.key});

  @override
  ConsumerState<WellnessTrendsScreen> createState() =>
      _WellnessTrendsScreenState();
}

class _WellnessTrendsScreenState extends ConsumerState<WellnessTrendsScreen> {
  @override
  void initState() {
    super.initState();
    // A day paged to in Workouts focus must not follow into the trends:
    // the pages they open show today.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref
          .read(wellnessDayChoiceProvider.notifier)
          .select(ref.read(wellnessTodayProvider));
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bars = MediaQuery.paddingOf(context);
    final span = ref.watch(trendSpanProvider);
    return TabScaffold.collapsing(
      title: l10n.tabWellness,
      body: CustomScrollView(
        key: const ValueKey('wellness_trends'),
        slivers: [
          SliverPadding(
            padding: EdgeInsets.only(top: bars.top),
            sliver: SliverToBoxAdapter(
              child: TabHeader(
                title: l10n.tabWellness,
                overline: l10n.wtrOverline,
              ),
            ),
          ),
          PinnedFilterBar(
            key: const Key('wellness_trend_spans'),
            resetKey: span,
            child: SegmentedPicker<TrendSpan>(
              values: TrendSpan.values,
              selected: span,
              labelOf: (span) => trendSpanName(l10n, span),
              onChanged: ref.read(trendSpanProvider.notifier).select,
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              16,
              4,
              16,
              28,
            ).underBottomBar(context),
            sliver: const SliverToBoxAdapter(child: _TrendRows()),
          ),
          const PinnedBarRoom(),
        ],
      ),
    );
  }
}

class _TrendRows extends ConsumerWidget {
  const _TrendRows();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rows = ref.watch(trendRowsProvider);
    return Column(
      key: const Key('wellness_trend_rows'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [for (final row in rows) _row(context, ref, row)],
    );
  }

  Widget _row(BuildContext context, WidgetRef ref, TrendRow row) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    void open(String route) => pushForDay(context, ref, route);
    Widget spaced(Widget child) =>
        Padding(padding: const EdgeInsets.only(bottom: 12), child: child);
    return switch (row) {
      TrendRow.readiness => spaced(
        ScoreTrendCard(
          key: const Key('wellness_trend_readiness'),
          title: l10n.wlReadiness,
          trend: ref.watch(readinessTrendProvider),
          color: c.ac,
          onTap: () => open(readinessRoute),
        ),
      ),
      TrendRow.sleepScore => spaced(
        ScoreTrendCard(
          key: const Key('wellness_trend_sleep_score'),
          title: l10n.wtrSleepScore,
          trend: ref.watch(sleepScoreTrendProvider),
          color: c.pu,
          onTap: () => open(sleepRoute),
        ),
      ),
      TrendRow.strain => spaced(
        StrainTrendCard(
          trend: ref.watch(strainTrendProvider),
          onTap: () => open(strainLoadRoute),
        ),
      ),
      TrendRow.sleepTiming => _section(
        SectionHeader(l10n.wtrSleepTiming, detail: l10n.wtrSleepTimingDetail),
        SleepTimingCard(onTap: () => open(sleepRoute)),
      ),
      TrendRow.checkIn => _section(
        SectionHeader(l10n.wtrCheckIn, detail: l10n.wtrCheckInDetail),
        const CheckInTrendCard(),
      ),
      TrendRow.biomarkers => const _Biomarkers(),
      TrendRow.body => _section(
        SectionHeader(l10n.wtBody),
        BodyTrendCard(onTap: () => context.push(bodyWeightRoute)),
      ),
      TrendRow.trainingLoad => const _Training(),
      TrendRow.biologicalAge => spaced(
        BiologicalAgeCard(
          age: ref.watch(
            biologicalAgeProvider(ref.watch(wellnessTodayProvider)),
          ),
        ),
      ),
      TrendRow.days => _section(
        SectionHeader(l10n.wtrDays),
        const PastDaysCard(),
      ),
    };
  }

  Widget _section(Widget header, Widget card) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      header,
      Padding(padding: const EdgeInsets.only(bottom: 12), child: card),
    ],
  );
}

/// The biomarker tiles of today, body weight left to Body; each opens its
/// trend page for today.
class _Biomarkers extends ConsumerWidget {
  const _Biomarkers();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(prefsProvider).value ?? const AppPrefs();
    final today = ref.watch(wellnessTodayProvider);
    final days = ref.watch(wellnessDaysProvider).value ?? const [];
    final stored = days.where((d) => d.day == today).firstOrNull;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: BiomarkersSection(
        tiles: ref.watch(trendTilesProvider),
        night: stored?.sleep,
        unit: prefs.weightUnit,
      ),
    );
  }
}

/// Training load and muscle recovery, from the training log (part 4, 7).
class _Training extends ConsumerWidget {
  const _Training();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final on = ref.watch(prefsProvider).value?.wellness;
    final today = ref.watch(wellnessTodayProvider);
    final load = trainingLoadOf(
      ref.watch(dayLoadsProvider),
      today,
      logStart: ref.watch(logStartProvider),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (on?.trainingLoadShown ?? true)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: TrainingLoadCard(
              load: load,
              notRecovering: ref.watch(notRecoveringProvider(today)),
            ),
          ),
        if (on?.muscleRecoveryShown ?? true)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: RecoveryCard(title: l10n.wlMuscleRecovery),
          ),
      ],
    );
  }
}
