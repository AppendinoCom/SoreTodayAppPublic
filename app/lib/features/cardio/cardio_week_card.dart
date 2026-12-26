import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../domain/cardio/weekly_mix.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/cardio_text.dart';
import '../common/stats/stats_widgets.dart';

/// The week's cardio plan and how far it is: a tick per planned session
/// of its own (hard, easy) and the minutes against the week's target,
/// blocks after lifting included.
class CardioWeekCard extends ConsumerWidget {
  const CardioWeekCard({required this.progress, super.key});

  final WeekProgress progress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final mix = progress.mix;
    final unit = ref.watch(distanceUnitProvider);
    final share = mix.minutes == 0
        ? 0.0
        : (progress.minutesDone / mix.minutes).clamp(0.0, 1.0);
    return StatsCard(
      key: const Key('cardio_week'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.cardioWeekTitle,
                  style: AppText.cardTitle.copyWith(color: c.tx),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            l10n.cardioWeekStreak(mix.weekIndex),
            style: AppText.caption.copyWith(color: c.mu),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < mix.hard; i++)
                _Slot(l10n.cardioMixHard, isDone: i < progress.hardDone),
              for (var i = 0; i < mix.easy; i++)
                _Slot(l10n.cardioMixEasy, isDone: i < progress.easyDone),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: share,
              minHeight: 8,
              color: c.ac,
              backgroundColor: c.seg,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            [
              l10n.cardioWeekSessions(progress.sessionsDone, mix.sessions),
              l10n.cardioWeekMinutes(progress.minutesDone, mix.minutes),
              if (progress.metersDone > 0)
                formatDistance(progress.metersDone, unit, l10n.localeName),
            ].join(' · '),
            style: AppText.secondary.copyWith(color: c.mu),
          ),
        ],
      ),
    );
  }
}

class _Slot extends StatelessWidget {
  const _Slot(this.label, {required this.isDone});

  final String label;
  final bool isDone;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isDone ? c.grl : c.seg,
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isDone ? Icons.check_circle_rounded : Icons.circle_outlined,
            size: 16,
            color: isDone ? c.gr : c.li,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: AppText.caption.copyWith(
              color: isDone ? c.tx : c.mu,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
