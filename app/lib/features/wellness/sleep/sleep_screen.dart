import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../data/prefs_provider.dart';
import '../../../domain/settings/app_prefs.dart';
import '../../../domain/wellness/sleep_day.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/glass/glass.dart';
import '../../common/stats/stats_widgets.dart';
import '../check_in/check_in_sheet.dart';
import '../wellness_dial.dart';
import '../wellness_providers.dart';
import '../wellness_text.dart';
import 'sleep_card.dart';
import 'sleep_contributors.dart';
import 'sleep_history.dart';
import 'sleep_providers.dart';
import 'sleep_stages.dart';
import 'sleep_text.dart';

/// The Sleep page (docs/WELLNESS.md §5.2, detail pages) of the day the
/// Wellness tab shows: the score with its contributors, the stages over
/// the night, the last 14 nights, the sleep bank and sleep needed. A night
/// logged in the check-in shows its three parts and is marked as typed.
/// With the scores switched off the page keeps the times, not the number.
class SleepScreen extends ConsumerWidget {
  const SleepScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final day = ref.watch(wellnessShownDayProvider);
    final isToday = day == ref.watch(wellnessTodayProvider);
    final inputs = ref.watch(sleepInputsProvider);
    final sleep = ref.watch(sleepDayProvider(day));
    final prefs = ref.watch(prefsProvider).value ?? const AppPrefs();
    final scored = prefs.wellness.scores;
    final night = sleep.night;
    return PageScaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(
        actions: [
          IconButton(
            key: const Key('sleep_info'),
            tooltip: l10n.wlInfo,
            onPressed: () => _info(context),
            icon: const Icon(Icons.info_outline_rounded),
          ),
        ],
      ),
      body: Builder(
        // Below the scaffold: its context knows the room the bars take.
        builder: (context) => ListView(
          key: const Key('sleep_list'),
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 28).underBars(context),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 4, 4, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.wlSleep,
                    style: AppText.screenTitle.copyWith(color: c.tx),
                  ),
                  Text(
                    _subtitle(context, sleep, isToday),
                    key: const Key('sleep_subtitle'),
                    style: AppText.bodySm.copyWith(color: c.mu),
                  ),
                ],
              ),
            ),
            if (night == null)
              _NoNight(isToday: isToday)
            else
              _ScoreCard(sleep: sleep, scored: scored),
            ..._nightSections(context, ref, sleep, scored),
            _Heading(
              l10n.slLast14,
              trailing: l10n.slGoal(goalText(l10n, inputs.goal)),
            ),
            NightsChart(inputs: inputs, day: day, isToday: isToday),
            _Heading(l10n.slBank),
            SleepBankCard(bank: sleep.bank),
            _Heading(isToday ? l10n.slNeededTonight : l10n.slNeededAfter),
            SleepNeededCard(needed: sleep.tonight),
          ],
        ),
      ),
    );
  }

  List<Widget> _nightSections(
    BuildContext context,
    WidgetRef ref,
    SleepDay sleep,
    bool scored,
  ) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final night = sleep.night;
    final measured = sleep.measured;
    final logged = sleep.logged;
    return [
      if (night case MeasuredNight(:final sleep) when sleep.hasStages) ...[
        _Heading(l10n.slStages),
        StatsCard(
          key: const Key('sleep_stages'),
          child: Column(
            children: [
              if (sleep.stages.isNotEmpty) ...[
                Hypnogram(night: sleep),
                const SizedBox(height: 14),
              ],
              StageBar(night: sleep),
            ],
          ),
        ),
      ],
      if (scored && night is MeasuredNight && measured != null) ...[
        _Heading(l10n.slContributors),
        MeasuredContributors(
          sleep: sleep,
          score: measured,
          night: night.sleep,
          stored: ref.watch(sleepInputsProvider).days[sleep.day],
        ),
        if (measured.missing.isNotEmpty) ...[
          const SizedBox(height: 12),
          MissingPartsNote(missing: measured.missing),
        ],
      ],
      if (scored && night is LoggedNight && logged != null) ...[
        _Heading(l10n.slContributors),
        LoggedContributors(sleep: sleep, score: logged, night: night),
      ],
      if (night is LoggedNight) ...[
        const SizedBox(height: 12),
        StatsCard(
          key: const Key('sleep_logged_note'),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.watch_outlined, size: 20, color: c.mu),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.slLoggedNote,
                  style: AppText.bodySm.copyWith(color: c.mu),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
          child: Text(
            l10n.slLoggedCaption,
            style: AppText.caption.copyWith(color: c.mu),
          ),
        ),
      ],
    ];
  }

  /// `Last night · 11:24 pm – 7:14 am · Apple Watch`; a past day names its
  /// date, a logged night has no source.
  String _subtitle(BuildContext context, SleepDay sleep, bool isToday) {
    final l10n = AppLocalizations.of(context);
    final when = isToday
        ? l10n.slLastNight
        : DateFormat.MMMMEEEEd(l10n.localeName).format(sleep.day.at(12, 0));
    return switch (sleep.night) {
      MeasuredNight(:final sleep) => [
        when,
        '${clockText(context, sleep.start)} – ${clockText(context, sleep.end)}',
        ?sleep.source,
      ].join(' · '),
      LoggedNight(:final bedtime, :final wakeTime) => [
        when,
        '${minuteText(context, bedtime.minutes)} – '
            '${minuteText(context, wakeTime.minutes)}',
      ].join(' · '),
      null => when,
    };
  }

  void _info(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.wlSleep),
        content: Text(l10n.slInfo),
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

class _Heading extends StatelessWidget {
  const _Heading(this.text, {this.trailing});

  final String text;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 10),
      child: Row(
        children: [
          Expanded(
            child: Text(text, style: AppText.section.copyWith(color: c.tx)),
          ),
          if (trailing != null)
            Text(trailing!, style: AppText.secondary.copyWith(color: c.mu)),
        ],
      ),
    );
  }
}

class _NoNight extends StatelessWidget {
  const _NoNight({required this.isToday});

  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return StatsCard(
      key: const Key('sleep_no_night'),
      child: Text(
        isToday ? l10n.wlNoSleepLastNight : l10n.wlNoSleepThatNight,
        style: AppText.bodyLg.copyWith(color: context.c.mu),
      ),
    );
  }
}

/// The score with its band, and the night's times under it. A logged
/// night shows time in bed and the quality answer, marked as typed.
class _ScoreCard extends StatelessWidget {
  const _ScoreCard({required this.sleep, required this.scored});

  final SleepDay sleep;
  final bool scored;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final night = sleep.night!;
    final score = sleep.score;
    final band = sleep.band;
    Widget figure(String value, String label) => Column(
      children: [
        Text(value, style: AppText.section.copyWith(color: c.tx)),
        Text(label, style: AppText.caption.copyWith(color: c.mu)),
      ],
    );
    return StatsCard(
      key: const Key('sleep_score_card'),
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 18),
      child: Column(
        children: [
          if (scored && score != null && band != null) ...[
            WellnessDial(color: c.pu, track: c.pul, value: score, size: 150),
            const SizedBox(height: 4),
            Text(
              sleepBandName(l10n, band),
              style: AppText.cardTitle.copyWith(color: c.pu),
            ),
            const SizedBox(height: 14),
          ],
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 28,
            runSpacing: 8,
            children: switch (night) {
              MeasuredNight(:final sleep) => [
                figure(durationText(l10n, sleep.asleepMinutes), l10n.slAsleep),
                figure(durationText(l10n, sleep.inBedMinutes), l10n.slInBed),
              ],
              LoggedNight(:final quality) => [
                figure(durationText(l10n, night.asleepMinutes), l10n.slInBed),
                if (quality != null)
                  figure(l10n.slQualityOf(quality), l10n.slQualityLabel),
              ],
            },
          ),
          if (night is LoggedNight) ...[
            const SizedBox(height: 12),
            LoggedChip(text: l10n.slLoggedByYou),
            const SizedBox(height: 4),
            TextButton(
              key: const Key('sleep_change_night'),
              onPressed: () => showCheckInSheet(context, sleep.day),
              child: Text(l10n.slChangeNight),
            ),
          ],
        ],
      ),
    );
  }
}
