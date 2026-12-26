import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../domain/wellness/sleep_day.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/stats/stats_widgets.dart';
import '../wellness_text.dart';
import 'sleep_stages.dart';

/// The Sleep card of the Wellness tab (docs/WELLNESS.md §5.2, 6): time
/// asleep against what the night needed, the stage bar when the night has
/// stages and, for today, *Tonight: …*. A night logged in the check-in
/// reads as typed: time in bed, no stages. A tap opens the Sleep page.
class SleepCard extends StatelessWidget {
  const SleepCard({required this.sleep, required this.isToday, super.key});

  /// A day with a night.
  final SleepDay sleep;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final night = sleep.night!;
    final needed = sleep.needed.minutes;
    final logged = night is LoggedNight;
    return StatsCard(
      key: const Key('wellness_sleep_card'),
      onTap: () => context.push(sleepRoute),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                l10n.wlSleep,
                style: AppText.cardTitle.copyWith(color: c.tx),
              ),
              if (logged) ...[
                const SizedBox(width: 8),
                LoggedChip(text: l10n.slLoggedByYou),
              ],
              const Spacer(),
              Icon(Icons.chevron_right_rounded, size: 22, color: c.li),
            ],
          ),
          const SizedBox(height: 8),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '${durationText(l10n, night.asleepMinutes)} ',
                  style: AppText.screenTitle.copyWith(color: c.tx),
                ),
                TextSpan(
                  text: logged
                      ? l10n.slInBedNeeded(durationText(l10n, needed))
                      : l10n.slAsleepNeeded(durationText(l10n, needed)),
                  style: AppText.secondary.copyWith(color: c.mu),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          _Progress(value: night.asleepMinutes / needed, color: c.pu),
          if (night case MeasuredNight(sleep: final measured)
              when measured.hasStages) ...[
            const SizedBox(height: 10),
            StageBar(night: measured),
          ],
          if (isToday) ...[
            Divider(height: 24, color: c.divider),
            _Tonight(sleep: sleep),
          ],
        ],
      ),
    );
  }
}

class _Tonight extends StatelessWidget {
  const _Tonight({required this.sleep});

  final SleepDay sleep;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final debt = sleep.bank.debt.round();
    return Row(
      key: const Key('wellness_sleep_tonight'),
      children: [
        Icon(Icons.bedtime_outlined, size: 20, color: c.pu),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            l10n.slTonight(durationText(l10n, sleep.tonight.minutes)),
            style: AppText.bodySm.copyWith(
              color: c.tx,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        if (debt > 0)
          Text(
            l10n.slDebt(durationText(l10n, debt)),
            style: AppText.caption.copyWith(color: c.mu),
          ),
      ],
    );
  }
}

/// A thin bar filled to [value] (0 … 1).
class _Progress extends StatelessWidget {
  const _Progress({required this.value, required this.color});

  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(4),
    child: LinearProgressIndicator(
      value: value.clamp(0, 1).toDouble(),
      minHeight: 8,
      color: color,
      backgroundColor: context.c.seg,
    ),
  );
}

/// The small grey chip that marks a night the lifter typed.
class LoggedChip extends StatelessWidget {
  const LoggedChip({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      key: const Key('sleep_logged_chip'),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: c.seg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_rounded, size: 14, color: c.mu),
          const SizedBox(width: 4),
          Text(
            text,
            style: AppText.caption.copyWith(
              color: c.tx,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
