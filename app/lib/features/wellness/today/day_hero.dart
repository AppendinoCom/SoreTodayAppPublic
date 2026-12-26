import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../domain/wellness/readiness.dart';
import '../../../domain/wellness/sleep_score.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/sentence_case.dart';
import '../../common/stats/stats_widgets.dart';
import '../check_in/check_in_sheet.dart';
import '../check_in/check_in_text.dart';
import '../readiness/readiness_text.dart';
import '../sleep/sleep_text.dart';
import '../wellness_dial.dart';
import '../wellness_providers.dart';
import '../wellness_text.dart';
import 'day_parts.dart';
import 'day_providers.dart';
import 'day_text.dart';

/// The Day hero of Wellness focus Today with a number (docs/APP_FOCUS.md
/// 3.2, 1; T1, T2, T4): the Readiness dial, big, with its band; the
/// night and the heart, or the check-in's answers; then *Check in* while
/// today's is open, else the day's line. With only a Sleep score the
/// Sleep dial takes the dial's place. A tap opens the Readiness page (the
/// Sleep page with Sleep only).
class DayScoreHero extends ConsumerWidget {
  const DayScoreHero({required this.view, super.key});

  final DayHeroView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final readiness = view.readiness;
    final line = switch (view.line) {
      final line? => dayLineText(
        l10n,
        line,
        ref.watch(tonightProvider),
        context,
      ),
      null => null,
    };
    return StatsCard(
      key: const Key('wellness_day_hero'),
      padding: const EdgeInsets.fromLTRB(16, 14, 12, 16),
      onTap: () {
        ref.read(wellnessDayChoiceProvider.notifier).select(view.day);
        context.go(readiness == null ? sleepRoute : readinessRoute);
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Overline(readiness: readiness),
          const SizedBox(height: 10),
          Row(
            children: [
              _Dial(view: view),
              const SizedBox(width: 16),
              Expanded(child: _Facts(view: view)),
            ],
          ),
          if (view.asksCheckIn) ...[
            Divider(height: 28, color: c.divider),
            DayCheckInRow(
              title: l10n.wtFeelTitle,
              body: l10n.wtFeelBody,
              label: l10n.ciCheckIn,
              onPressed: () => showCheckInSheet(context, view.day),
            ),
          ] else if (line != null) ...[
            const SizedBox(height: 12),
            DayLineRow(text: line, calm: readiness?.band == ReadinessBand.high),
          ],
        ],
      ),
    );
  }
}

/// READINESS (or SLEEP), where the number came from, and the chevron.
class _Overline extends StatelessWidget {
  const _Overline({required this.readiness});

  final Readiness? readiness;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final readiness = this.readiness;
    final source = readiness == null
        ? null
        : readiness.learning
        ? l10n.rdLearningNormal
        : readiness.source == ReadinessSource.checkIn
        ? readinessSourceText(l10n, readiness.source)
        : null;
    // The chip takes the room the row has and moves under the overline
    // when it does not fit beside it, so it is never cut short.
    return Row(
      children: [
        Expanded(
          child: Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                readiness == null
                    ? l10n.wlSleep.upperIn(context)
                    : l10n.rdOverline,
                style: AppText.eyebrow.copyWith(color: c.mu),
              ),
              if (source != null) DayChip(text: source),
            ],
          ),
        ),
        Icon(Icons.chevron_right_rounded, size: 22, color: c.li),
      ],
    );
  }
}

/// The dial with the band under the number.
class _Dial extends StatelessWidget {
  const _Dial({required this.view});

  final DayHeroView view;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final readiness = view.readiness;
    final (color, track) = readiness == null
        ? (c.pu, c.pul)
        : readinessColors(c, readiness.band);
    final value = readiness?.score ?? view.sleep.score!;
    final word = readiness == null
        ? sleepBandName(l10n, sleepBandOf(value))
        : readinessBandName(l10n, readiness.band);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        WellnessDial(color: color, track: track, value: value, size: 112),
        const SizedBox(height: 4),
        Text(
          word,
          key: const Key('wellness_day_band'),
          style: AppText.cardTitle.copyWith(color: color),
        ),
      ],
    );
  }
}

/// Three facts beside the dial: the night, then HRV and night heart rate
/// with an arrow when outside the normal range; from the check-in alone,
/// the night and two of its answers.
class _Facts extends StatelessWidget {
  const _Facts({required this.view});

  final DayHeroView view;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final readiness = view.readiness;
    final hrv = readiness?.part(ReadinessPartKind.hrv);
    final hr = readiness?.part(ReadinessPartKind.nightHr);
    final checkIn = view.checkIn;
    final night = view.sleep.night;
    final score = view.sleep.score;
    final facts = <Widget>[
      if (night != null)
        DayFact(
          label: l10n.wtFactSleep,
          value: score == null
              ? durationText(l10n, night.asleepMinutes)
              : l10n.wtFactSleepValue(
                  score,
                  durationText(l10n, night.asleepMinutes),
                ),
        ),
      if (hrv?.value case final value?)
        DayFact(
          label: l10n.wtFactHrv,
          value: l10n.wtFactHrvValue(value.round()),
          trend: trendOf(hrv!),
        ),
      if (hr?.value case final value?)
        DayFact(
          label: l10n.wtFactNightHr,
          value: l10n.wtFactNightHrValue(value.round()),
          trend: trendOf(hr!),
          higherIsWorse: true,
        ),
      if (hrv == null && hr == null && checkIn != null) ...[
        DayFact(
          label: l10n.wtFactRested,
          value: answerText(l10n, checkIn.rested),
        ),
        DayFact(
          label: l10n.wtFactStress,
          value: answerText(l10n, checkIn.stress),
        ),
      ],
    ];
    return Column(
      key: const Key('wellness_day_facts'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final fact in facts.take(3))
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: fact,
          ),
      ],
    );
  }
}
