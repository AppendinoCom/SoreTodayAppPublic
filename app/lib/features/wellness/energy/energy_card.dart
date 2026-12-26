import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../domain/wellness/energy.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/stats/stats_widgets.dart';
import '../wellness_text.dart';
import 'energy_info_sheet.dart';

/// The Energy card of the Wellness tab (docs/WELLNESS.md §7.2, board E1):
/// the number now, *By tonight* as a second, smaller number, the bar with
/// a tick where tonight lands, and an *i* with what it is made of.
class EnergyCard extends StatelessWidget {
  const EnergyCard({
    required this.estimate,
    this.withPlanned = true,
    super.key,
  });

  final EnergyEstimate estimate;

  /// *By tonight* counts training still planned today. Wellness focus
  /// plans none, so there it speaks of today's activity only.
  final bool withPlanned;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final now = estimate.now;
    final tonight = estimate.tonight;
    final bedtime = estimate.bedtime;
    return StatsCard(
      key: const Key('wellness_energy'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                l10n.enEnergy,
                style: AppText.cardTitle.copyWith(color: c.tx),
              ),
              const SizedBox(width: 8),
              _Chip(text: l10n.enEstimate),
              const Spacer(),
              IconButton(
                key: const Key('energy_info'),
                tooltip: l10n.enInfoLabel,
                visualDensity: VisualDensity.compact,
                onPressed: () =>
                    showEnergyInfo(context, estimate, withPlanned: withPlanned),
                icon: Icon(Icons.info_outline_rounded, size: 20, color: c.li),
              ),
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '${now.value}',
                key: const Key('energy_now'),
                style: AppText.big.copyWith(color: c.tx),
              ),
              const SizedBox(width: 6),
              Text(l10n.enNow, style: AppText.secondary.copyWith(color: c.mu)),
              const Spacer(),
              if (tonight != null) ...[
                Text(
                  '${tonight.value}',
                  key: const Key('energy_tonight'),
                  style: AppText.section.copyWith(color: c.mu, fontSize: 20),
                ),
                const SizedBox(width: 6),
                Text(
                  l10n.enByTonight,
                  style: AppText.caption.copyWith(color: c.mu),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          _EnergyBar(now: now.value, tonight: tonight?.value),
          const SizedBox(height: 6),
          Text(
            tonight == null || bedtime == null
                ? l10n.enCaptionNoBedtime(now.readiness)
                : withPlanned
                ? l10n.enCaption(now.readiness, clockText(context, bedtime))
                : l10n.enCaptionDone(
                    now.readiness,
                    clockText(context, bedtime),
                  ),
            style: AppText.caption.copyWith(color: c.mu),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: c.seg,
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Text(
        text,
        style: AppText.caption.copyWith(
          color: c.mu,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

/// The bar: filled to the number now, a tick where tonight lands.
class _EnergyBar extends StatelessWidget {
  const _EnergyBar({required this.now, this.tonight});

  final int now;
  final int? tonight;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return ExcludeSemantics(
      child: SizedBox(
        height: 16,
        child: LayoutBuilder(
          builder: (context, box) {
            final width = box.maxWidth;
            final tick = tonight;
            return Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  top: 3,
                  height: 10,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: c.seg,
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  top: 3,
                  height: 10,
                  width: width * now / 100,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: c.gr,
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                ),
                if (tick != null)
                  Positioned(
                    left: (width * tick / 100 - 1.25).clamp(0, width - 2.5),
                    top: 0,
                    width: 2.5,
                    height: 16,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: c.tx.withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
