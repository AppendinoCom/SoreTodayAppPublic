import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../domain/wellness/readiness.dart';
import '../../../domain/wellness/readiness_answer.dart';
import '../../../domain/wellness/sleep_score.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/sentence_case.dart';
import '../../common/stats/stats_widgets.dart';
import '../check_in/check_in_sheet.dart';
import '../sleep/sleep_text.dart';
import '../wellness_dial.dart';
import '../wellness_providers.dart';
import '../wellness_text.dart';
import 'readiness_actions.dart';
import 'readiness_providers.dart';
import 'readiness_text.dart';

/// Readiness on Today (docs/WELLNESS.md §3.3, board C1, D1–D7): the
/// number and its band, HRV and night heart rate against the normal
/// range, time asleep and one line of advice. With a Sleep score only,
/// the Sleep number. While today's check-in is unanswered the card
/// carries *Check in* under the number. A tap opens the Readiness page
/// (the Sleep page with Sleep only). Nothing without either number.
class TodayReadinessCard extends ConsumerWidget {
  const TodayReadinessCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayReadinessProvider);
    if (today == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: _Card(today: today),
    );
  }
}

class _Card extends ConsumerWidget {
  const _Card({required this.today});

  final TodayReadiness today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final view = today.view;
    final readiness = view.readiness;
    final line = readinessLineText(l10n, view);
    return StatsCard(
      key: const Key('today_readiness'),
      padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
      // The page shows the day of the Wellness tab: today, from here.
      onTap: () {
        ref.read(wellnessDayChoiceProvider.notifier).select(view.day);
        context.go(readiness == null ? sleepRoute : readinessRoute);
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (readiness != null)
            _Head.readiness(l10n, c, readiness)
          else
            _Head.sleep(l10n, c, view.sleep.score!),
          const SizedBox(height: 12),
          _Chips(view: view),
          if (today.asksCheckIn) ...[
            Divider(height: 24, color: c.divider),
            const _CheckInRow(),
          ] else if (line != null) ...[
            Divider(height: 24, color: c.divider),
            _LineRow(view: view, line: line),
          ],
        ],
      ),
    );
  }
}

/// The card's one line, and *Change* beside an answer that can still
/// change (READINESS_PLAN.md §11.3): it brings the offer back.
class _LineRow extends ConsumerWidget {
  const _LineRow({required this.view, required this.line});

  final ReadinessView view;
  final String line;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final answered = answeredLineText(AppLocalizations.of(context), view);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          answered == null
              ? Icons.info_outline_rounded
              : view.chose == ReadinessChoice.hold
              ? Icons.scale_outlined
              : Icons.eco_outlined,
          size: 18,
          color: answered != null && view.chose == ReadinessChoice.hold
              ? c.tx
              : c.am,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            line,
            key: const Key('today_readiness_line'),
            style: AppText.bodySm.copyWith(color: c.tx),
          ),
        ),
        if (answered != null && view.canChange)
          TextButton(
            key: const Key('readiness_answer_change'),
            style: TextButton.styleFrom(
              foregroundColor: c.acd,
              minimumSize: Size.zero,
              padding: const EdgeInsets.only(left: 12),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.compact,
            ),
            onPressed: () => ref.read(readinessActionsProvider).answer(null),
            child: Text(AppLocalizations.of(context).rdChange),
          ),
      ],
    );
  }
}

/// The small dial, the overline, the band and where it comes from.
class _Head extends StatelessWidget {
  const _Head({
    required this.overline,
    required this.value,
    required this.word,
    required this.color,
    required this.track,
    this.sub,
  });

  factory _Head.readiness(
    AppLocalizations l10n,
    AppPalette c,
    Readiness readiness,
  ) {
    final (color, track) = readinessColors(c, readiness.band);
    return _Head(
      overline: l10n.rdOverline,
      value: readiness.score,
      word: readinessBandName(l10n, readiness.band),
      color: color,
      track: track,
      sub: readiness.learning
          ? l10n.rdLearningNormal
          : readinessSourceText(l10n, readiness.source),
    );
  }

  factory _Head.sleep(AppLocalizations l10n, AppPalette c, int score) => _Head(
    overline: l10n.upper(l10n.wlSleep),
    value: score,
    word: sleepBandName(l10n, sleepBandOf(score)),
    color: c.pu,
    track: c.pul,
  );

  final String overline;
  final int value;
  final String word;
  final Color color;
  final Color track;
  final String? sub;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final sub = this.sub;
    return Row(
      children: [
        WellnessDial(color: color, track: track, value: value, size: 64),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(overline, style: AppText.eyebrow.copyWith(color: c.mu)),
              Text(
                word,
                key: const Key('today_readiness_band'),
                style: AppText.screenTitle.copyWith(color: color),
              ),
              if (sub != null)
                Text(sub, style: AppText.secondary.copyWith(color: c.mu)),
            ],
          ),
        ),
        Icon(Icons.chevron_right_rounded, size: 22, color: c.li),
      ],
    );
  }
}

/// HRV and night heart rate with an arrow when outside the normal range,
/// and time asleep.
class _Chips extends StatelessWidget {
  const _Chips({required this.view});

  final ReadinessView view;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final readiness = view.readiness;
    final hrv = readiness?.part(ReadinessPartKind.hrv);
    final hr = readiness?.part(ReadinessPartKind.nightHr);
    final asleep = view.sleep.night?.asleepMinutes;
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: [
        if (hrv != null)
          _Chip(
            text: l10n.rdChipHrv(hrv.value!.round()),
            arrow: _arrow(hrv),
            worse: (hrv.z ?? 0) < 0,
          ),
        if (hr != null)
          _Chip(
            text: l10n.rdChipNightHr(hr.value!.round()),
            arrow: _arrow(hr),
            worse: (hr.z ?? 0) < 0,
          ),
        if (asleep != null)
          _Chip(text: l10n.wlAsleep(durationText(l10n, asleep))),
      ],
    );
  }

  /// Up or down when the value is outside the normal range.
  IconData? _arrow(ReadinessPart part) {
    final range = part.baseline?.normalRange;
    final value = part.value;
    if (range == null || value == null) return null;
    if (value > range.high) return Icons.arrow_upward_rounded;
    if (value < range.low) return Icons.arrow_downward_rounded;
    return null;
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.text, this.arrow, this.worse = false});

  final String text;
  final IconData? arrow;
  final bool worse;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final arrow = this.arrow;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.divider,
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              text,
              style: AppText.secondary.copyWith(
                color: c.tx,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (arrow != null)
              Icon(arrow, size: 14, color: worse ? c.am : c.mu),
          ],
        ),
      ),
    );
  }
}

/// *Add how you feel* with *Check in*, under a number the watch gave.
class _CheckInRow extends ConsumerWidget {
  const _CheckInRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final today = ref.watch(todayReadinessProvider)!.view.day;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.rdAddFeel,
                style: AppText.cardTitleSm.copyWith(color: c.tx),
              ),
              Text(
                l10n.rdAddFeelBody,
                style: AppText.secondary.copyWith(color: c.mu),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        FilledButton(
          key: const Key('today_readiness_check_in'),
          // The theme's buttons fill the width; in a row it must not.
          style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
          onPressed: () => showCheckInSheet(context, today),
          child: Text(l10n.ciCheckIn),
        ),
      ],
    );
  }
}
