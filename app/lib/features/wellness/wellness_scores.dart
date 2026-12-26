import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../data/health/health_providers.dart';
import '../../domain/wellness/sleep_day.dart';
import '../../domain/wellness/strain.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/notice/notice.dart';
import '../common/proposal_day.dart' show healthStoreName;
import '../common/stats/stats_widgets.dart';
import '../../domain/wellness/readiness.dart';
import '../../domain/wellness/readiness_advice.dart';
import 'readiness/readiness_providers.dart';
import 'readiness/readiness_text.dart';
import 'sleep/sleep_text.dart';
import 'wellness_dial.dart';
import 'wellness_text.dart';
import 'wellness_view.dart';

/// The row of dials (docs/WELLNESS.md §5.2, 2): Readiness and Sleep while
/// their switch is on and there is a health store or a logged night,
/// Strain while training load is on. Readiness has no score yet and Sleep
/// none without a night: each is then drawn empty with the reason.
class WellnessDialsCard extends StatelessWidget {
  const WellnessDialsCard({
    required this.scores,
    required this.strain,
    required this.isToday,
    this.sleep,
    this.readiness,
    super.key,
  });

  /// `null` hides Readiness and Sleep.
  final ScoresView? scores;

  /// The day's Sleep: with a score the Sleep dial is filled.
  final SleepDay? sleep;

  /// The day's Readiness: with a score the Readiness dial is filled, and
  /// the Strain dial draws the range to aim for.
  final ReadinessView? readiness;

  /// `null` hides Strain.
  final DayStrain? strain;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final scores = this.scores;
    final strain = this.strain;
    final reason = scores == null ? null : _reason(l10n, scores);
    return StatsCard(
      key: const Key('wellness_dials'),
      padding: const EdgeInsets.fromLTRB(8, 16, 8, 14),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (scores != null) ...[
                Expanded(child: _readiness(l10n, c, scores)),
                Expanded(child: _sleep(l10n, c, scores)),
              ],
              if (strain != null)
                Expanded(
                  child: StrainDial(
                    strain: strain,
                    isToday: isToday,
                    target: readiness?.target,
                  ),
                ),
            ],
          ),
          if (reason != null) ...[
            const SizedBox(height: 10),
            Text(
              reason,
              key: const Key('wellness_dials_reason'),
              textAlign: TextAlign.center,
              style: AppText.secondary.copyWith(color: c.mu),
            ),
          ],
        ],
      ),
    );
  }

  Widget _readiness(AppLocalizations l10n, AppPalette c, ScoresView scores) {
    if (readiness?.readiness case final score?) {
      return ReadinessDial(readiness: score);
    }
    final learning = scores.state == ScoresState.learning;
    return LabelledDial(
      key: const Key('wellness_dial_readiness'),
      dial: WellnessDial(
        color: c.ac,
        track: c.acl,
        center: learning
            ? l10n.wlLearningCount(scores.nights, scores.learningOf)
            : null,
      ),
      name: l10n.wlReadiness,
      line: _stateWord(l10n, scores.state),
      lineColor: c.mu,
    );
  }

  Widget _sleep(AppLocalizations l10n, AppPalette c, ScoresView scores) {
    final score = sleep?.score;
    if (score != null) {
      return SleepDial(score: score);
    }
    final asleep = scores.asleepMinutes;
    return LabelledDial(
      key: const Key('wellness_dial_sleep'),
      dial: WellnessDial(color: c.pu, track: c.pul),
      name: l10n.wlSleep,
      line: asleep != null
          ? l10n.wlAsleep(durationText(l10n, asleep))
          : _stateWord(l10n, scores.state),
      lineColor: asleep != null ? c.pu : c.mu,
    );
  }

  String _stateWord(AppLocalizations l10n, ScoresState state) =>
      switch (state) {
        ScoresState.notConnected || ScoresState.noNight => l10n.wlNoData,
        ScoresState.needsAccess => l10n.wlNeedsAccess,
        ScoresState.learning => l10n.wlLearning,
        ScoresState.notScored => l10n.wlNotScored,
      };

  String? _reason(AppLocalizations l10n, ScoresView scores) =>
      switch (scores.state) {
        // A night logged in the check-in is a night: no reason to give.
        ScoresState.noNight when sleep?.night != null => null,
        ScoresState.noNight =>
          isToday ? l10n.wlNoSleepLastNight : l10n.wlNoSleepThatNight,
        ScoresState.learning => l10n.wlLearningOf(
          scores.nights,
          scores.learningOf,
        ),
        _ => null,
      };
}

/// The Sleep dial with the night's score and its band; a tap opens the
/// Sleep page.
class SleepDial extends StatelessWidget {
  const SleepDial({required this.score, super.key});

  final int score;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return LabelledDial(
      key: const Key('wellness_dial_sleep'),
      onTap: () => context.push(sleepRoute),
      dial: WellnessDial(color: c.pu, track: c.pul, value: score),
      name: l10n.wlSleep,
      line: sleepBandName(l10n, sleepBandOf(score)),
      lineColor: c.pu,
    );
  }
}

/// The Readiness dial with the morning's score and its band (*Learning*
/// while a heart normal is still being learned); a tap opens the
/// Readiness page.
class ReadinessDial extends StatelessWidget {
  const ReadinessDial({required this.readiness, super.key});

  final Readiness readiness;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final (color, track) = readinessColors(c, readiness.band);
    return LabelledDial(
      key: const Key('wellness_dial_readiness'),
      onTap: () => context.push(readinessRoute),
      dial: WellnessDial(color: color, track: track, value: readiness.score),
      name: l10n.wlReadiness,
      line: readiness.learning
          ? l10n.wlLearning
          : readinessBandName(l10n, readiness.band),
      lineColor: readiness.learning ? c.mu : color,
    );
  }
}

/// The Strain dial: the day's number and its load points, with the range
/// Readiness sets for today drawn on it; a tap opens Strain and load.
class StrainDial extends StatelessWidget {
  const StrainDial({
    required this.strain,
    required this.isToday,
    this.target,
    super.key,
  });

  final DayStrain strain;
  final bool isToday;
  final StrainTarget? target;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final total = points(strain.load.total);
    return LabelledDial(
      key: const Key('wellness_dial_strain'),
      onTap: () => context.push(strainLoadRoute),
      dial: WellnessDial(
        color: c.ex,
        track: c.exl,
        value: strain.shown,
        target: switch (target) {
          final t? => (low: t.low, high: t.high),
          null => null,
        },
      ),
      name: l10n.wlStrain,
      line: total > 0
          ? l10n.wlStrainSub(total)
          : isToday
          ? l10n.wlNothingYet
          : l10n.wlRestDay,
      lineColor: total > 0 ? c.ex : c.mu,
    );
  }
}

/// What connecting a health store adds, for a lifter with none (W2): the
/// Readiness and Sleep scores. Strain, load and recovery need no watch.
class ConnectWellnessCard extends ConsumerWidget {
  const ConnectWellnessCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final store = healthStoreName(l10n);
    return _OfferCard(
      key: const Key('wellness_connect'),
      title: l10n.wlAddTitle,
      body: l10n.wlAddBody,
      action: l10n.wlConnect(store),
      note: l10n.wlConnectNote,
      onPressed: () async {
        final notices = Notices.of(context);
        final denied = l10n.healthDenied(store);
        if (!await ref.read(healthSwitchProvider).turnOn()) {
          notices.error(denied);
        }
      },
    );
  }
}

/// For a lifter who connected before Wellness read sleep and heart data:
/// one tap asks for them (W5).
class AllowWellnessCard extends ConsumerWidget {
  const AllowWellnessCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return _OfferCard(
      key: const Key('wellness_allow'),
      title: l10n.wlNewTitle,
      body: l10n.wlNewBody(healthStoreName(l10n)),
      action: l10n.wlAllowAction,
      onPressed: () => ref.read(healthSwitchProvider).allowWellness(),
    );
  }
}

class _OfferCard extends StatelessWidget {
  const _OfferCard({
    required this.title,
    required this.body,
    required this.action,
    required this.onPressed,
    this.note,
    super.key,
  });

  final String title;
  final String body;
  final String action;
  final String? note;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final note = this.note;
    return StatsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.bedtime_outlined, color: c.pu, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: AppText.cardTitle.copyWith(color: c.tx),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(body, style: AppText.bodySm.copyWith(color: c.mu)),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(onPressed: onPressed, child: Text(action)),
          ),
          if (note != null) ...[
            const SizedBox(height: 8),
            Center(
              child: Text(note, style: AppText.caption.copyWith(color: c.mu)),
            ),
          ],
        ],
      ),
    );
  }
}
