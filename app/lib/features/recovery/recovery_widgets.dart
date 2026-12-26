import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/recovery/recovery.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/recovery/body_figure.dart';
import '../common/recovery/recovery_format.dart';
import '../common/stats/muscle_labels.dart';

/// The colours of the map from tired to fresh, with the two ends named.
class FreshnessLegend extends StatelessWidget {
  const FreshnessLegend({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final label = AppText.caption.copyWith(color: c.mu);
    return Row(
      children: [
        Text(l10n.recLegendTired, style: label),
        const SizedBox(width: 10),
        Expanded(
          child: Container(
            height: 6,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(3),
              gradient: LinearGradient(
                colors: [
                  for (var step = 0; step <= 10; step++)
                    freshnessColor(c, step / 10),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Text(l10n.recLegendFresh, style: label),
      ],
    );
  }
}

/// One muscle of the list: its name, when it is whole again, how
/// recovered it is as a number and as a bar.
class MuscleRow extends StatelessWidget {
  const MuscleRow({
    required this.muscle,
    required this.now,
    required this.onTap,
    this.isSelected = false,
    super.key,
  });

  final MuscleRecovery muscle;
  final DateTime now;
  final VoidCallback onTap;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final color = freshnessColor(c, muscle.freshness);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(
                  child: Text(
                    muscleLabel(l10n, muscle.muscle),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.cardTitleSm.copyWith(
                      color: c.tx,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.w500,
                    ),
                  ),
                ),
                Text(
                  readyLabel(l10n, muscle, now),
                  style: AppText.caption.copyWith(color: c.mu),
                ),
                SizedBox(
                  width: 52,
                  child: Text(
                    l10n.recPercent(muscle.percent),
                    textAlign: TextAlign.end,
                    style: AppText.counter.copyWith(color: c.tx),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 7),
            ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: SizedBox(
                height: 5,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ColoredBox(color: c.seg),
                    FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      // A sliver stays when a muscle is used up, so the
                      // bar still says which colour it is.
                      widthFactor: muscle.freshness.clamp(0.03, 1.0),
                      child: ColoredBox(color: color),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The way from the map to a workout made from it.
class GenerateBanner extends StatelessWidget {
  const GenerateBanner({required this.onTap, super.key});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return Material(
      key: const Key('recovery_generate'),
      color: c.acl,
      borderRadius: BorderRadius.circular(AppRadii.card),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: c.ac,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.auto_awesome_rounded,
                  size: 20,
                  color: c.onAccent,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.recGenerate,
                      style: AppText.cardTitle.copyWith(color: c.tx),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.recGenerateHint,
                      style: AppText.caption.copyWith(color: c.acd),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: c.acd),
            ],
          ),
        ),
      ),
    );
  }
}
