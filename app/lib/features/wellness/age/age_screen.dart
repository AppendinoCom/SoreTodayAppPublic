import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../data/health/health_providers.dart';
import '../../../data/prefs_provider.dart';
import '../../../domain/settings/wellness_prefs.dart';
import '../../../domain/wellness/biological_age.dart';
import '../../../domain/wellness/biological_age_rules.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/glass/glass.dart';
import '../../common/notice/notice.dart';
import '../../common/proposal_day.dart' show healthStoreName;
import '../../common/stats/stats_widgets.dart';
import '../wellness_providers.dart';
import 'age_factors.dart';
import 'age_actions.dart';
import 'age_providers.dart';
import 'age_scale.dart';
import 'age_text.dart';

/// The Biological age page (docs/WELLNESS.md part 9, board A2–A4): the
/// estimate and what it is built from, each factor with the years it adds
/// or takes, those left out and why, and that it is an estimate.
class BiologicalAgeScreen extends ConsumerWidget {
  const BiologicalAgeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final day = ref.watch(wellnessShownDayProvider);
    final age = ref.watch(biologicalAgeProvider(day));
    final estimate = age.estimate;
    return PageScaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(
        actions: [
          IconButton(
            key: const Key('biological_age_info'),
            tooltip: l10n.wlInfo,
            onPressed: () => _info(context),
            icon: const Icon(Icons.info_outline_rounded),
          ),
        ],
      ),
      body: Builder(
        builder: (context) => ListView(
          key: const Key('biological_age_list'),
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 28).underBars(context),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 4, 4, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.baTitle,
                    style: AppText.screenTitle.copyWith(color: c.tx),
                  ),
                  Text(
                    l10n.baSubtitle,
                    style: AppText.bodySm.copyWith(color: c.mu),
                  ),
                ],
              ),
            ),
            if (estimate != null)
              _EstimateCard(age: age, estimate: estimate)
            else if (age.missing == AgeMissing.birthYear)
              const _BirthYearCard()
            else
              _TooLittleCard(age: age),
            _Heading(
              estimate == null ? l10n.baWillUse : l10n.baWhatMoves,
              trailing: l10n.baYears,
            ),
            AgeFactorsCard(age: age),
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
              child: Text(
                l10n.baNotMedical,
                key: const Key('biological_age_not_medical'),
                style: AppText.secondary.copyWith(color: c.mu),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _info(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.baTitle),
        content: Text(l10n.baInfo),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.wlDone),
          ),
        ],
      ),
    );
  }
}

class _EstimateCard extends StatelessWidget {
  const _EstimateCard({required this.age, required this.estimate});

  final BiologicalAge age;
  final double estimate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final habits = age.habits;
    return StatsCard(
      key: const Key('biological_age_estimate'),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                yearsText(l10n, estimate),
                key: const Key('biological_age_page_value'),
                style: AppText.screenTitle.copyWith(color: c.tx, fontSize: 48),
              ),
              const SizedBox(width: 8),
              Text(
                l10n.baYears,
                style: AppText.secondary.copyWith(color: c.mu),
              ),
            ],
          ),
          AgeScale(age: age.age!, estimate: estimate),
          const SizedBox(height: 10),
          Text(
            l10n.baHabitsRead(gapText(l10n, age)),
            style: AppText.bodySm.copyWith(color: c.tx),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.baBuiltFrom(
              l10n.baNights(habits.sleepNights),
              l10n.baHeartDays(habits.heartDays),
              l10n.baCheckIns(habits.checkIns),
            ),
            key: const Key('biological_age_built_from'),
            style: AppText.secondary.copyWith(color: c.mu),
          ),
        ],
      ),
    );
  }
}

/// Fewer than 7 days with a sleep value (board A4): what is missing and
/// the two ways in, each offered only while it is off.
class _TooLittleCard extends ConsumerWidget {
  const _TooLittleCard({required this.age});

  final BiologicalAge age;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final connected = ref.watch(healthEnabledProvider).value ?? false;
    final checkIn = ref.watch(prefsProvider).value?.wellness.dailyCheckIn;
    final store = healthStoreName(l10n);
    return StatsCard(
      key: const Key('biological_age_too_little_page'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.bedtime_outlined, color: c.pu, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.baNotEnough,
                      style: AppText.cardTitle.copyWith(color: c.tx),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.baNotEnoughBody(
                        AgeRules.minimumSleepNights,
                        age.habits.sleepNights,
                      ),
                      style: AppText.bodySm.copyWith(color: c.mu),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (!connected) ...[
            const SizedBox(height: 14),
            FilledButton(
              key: const Key('biological_age_connect'),
              onPressed: () async {
                final notices = Notices.of(context);
                final denied = l10n.healthDenied(store);
                if (!await ref.read(healthSwitchProvider).turnOn()) {
                  notices.error(denied);
                }
              },
              child: Text(l10n.wlConnect(store)),
            ),
          ],
          if (checkIn == false) ...[
            const SizedBox(height: 8),
            OutlinedButton(
              key: const Key('biological_age_check_in'),
              onPressed: () => ref
                  .read(prefsProvider.notifier)
                  .set(WellnessPrefs.keyDailyCheckIn, true),
              child: Text(l10n.baCheckInEachMorning),
            ),
          ],
        ],
      ),
    );
  }
}

/// No birth year: the calendar age is not known (the card's state too).
class _BirthYearCard extends StatelessWidget {
  const _BirthYearCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return StatsCard(
      key: const Key('biological_age_birth_year_page'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            needsBirthYearText(context),
            style: AppText.bodySm.copyWith(color: c.mu),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () => openBirthYear(context),
            child: Text(l10n.baAddBirthYear),
          ),
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text, {required this.trailing});

  final String text;
  final String trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 22, 4, 10),
      child: Row(
        children: [
          Expanded(
            child: Text(text, style: AppText.section.copyWith(color: c.tx)),
          ),
          Text(trailing, style: AppText.secondary.copyWith(color: c.mu)),
        ],
      ),
    );
  }
}
