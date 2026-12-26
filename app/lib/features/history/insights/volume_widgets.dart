import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../domain/stats/muscle_volume.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/formatting.dart';
import '../../common/recovery/body_figure.dart';
import '../../common/stats/muscle_labels.dart';

/// Sets a week at which a muscle of the figure takes the full colour.
const fullColourSets = 20.0;

/// The colour of a muscle that got [perWeek] sets a week: the empty track
/// for none, then lighter to the full accent at [fullColourSets].
Color volumeColor(AppPalette c, double perWeek) {
  if (perWeek <= 0) return c.seg;
  final share = (perWeek / fullColourSets).clamp(0.0, 1.0);
  return Color.lerp(c.seg, c.ac, 0.25 + 0.75 * share)!;
}

/// `12.5` as the locale writes it, at most one decimal.
String formatSets(double sets, String locale) =>
    formatNumber((sets * 10).round() / 10, locale);

/// The figure front and back, each muscle shaded by its sets a week.
class VolumeFigures extends StatelessWidget {
  const VolumeFigures({
    required this.volume,
    required this.selected,
    required this.onMuscle,
    super.key,
  });

  final MuscleVolume volume;
  final String? selected;
  final ValueChanged<String> onMuscle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final side in BodySide.values)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  BodyFigure.colored(
                    key: Key('volume_figure_${side.name}'),
                    side: side,
                    colorOf: (muscle) => volumeColor(c, volume.perWeek(muscle)),
                    selected: selected,
                    onMuscle: onMuscle,
                  ),
                  const SizedBox(height: 8),
                  Text(switch (side) {
                    BodySide.front => l10n.recFront,
                    BodySide.back => l10n.recBack,
                  }, style: AppText.caption.copyWith(color: c.mu)),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// What the shades of the figure mean: none, ten, twenty and more sets a
/// week.
class VolumeLegend extends StatelessWidget {
  const VolumeLegend({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final style = AppText.caption.copyWith(color: c.mu);
    Widget swatch(double sets) => Container(
      width: 14,
      height: 14,
      margin: const EdgeInsets.only(right: 5),
      decoration: BoxDecoration(
        color: volumeColor(c, sets),
        borderRadius: BorderRadius.circular(4),
      ),
    );
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 14,
      runSpacing: 6,
      children: [
        for (final (sets, label) in [
          (0.0, '0'),
          (5.0, '5'),
          (10.0, '10'),
          (fullColourSets, '20+'),
        ])
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              swatch(sets),
              Text(label, style: style),
            ],
          ),
        Text(l10n.volLegendUnit, style: style),
      ],
    );
  }
}

/// One muscle of the list: its sets a week as a bar over a light band of
/// the usual range, and the change against the period before.
class VolumeRow extends StatelessWidget {
  const VolumeRow({
    required this.muscle,
    required this.perWeek,
    required this.before,
    required this.scale,
    required this.isSelected,
    required this.onTap,
    super.key,
  });

  final String muscle;
  final double perWeek;

  /// Sets a week in the period before.
  final double before;

  /// Sets a week at the end of the bar's track.
  final double scale;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.field),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 9),
        decoration: BoxDecoration(
          color: isSelected ? c.acl : null,
          borderRadius: BorderRadius.circular(AppRadii.field),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 100,
              child: Text(
                muscleLabel(l10n, muscle),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.secondary.copyWith(
                  color: c.tx,
                  fontWeight: isSelected ? FontWeight.w600 : null,
                ),
              ),
            ),
            Expanded(child: _bar(c)),
            SizedBox(
              width: 40,
              child: Text(
                formatSets(perWeek, l10n.localeName),
                textAlign: TextAlign.right,
                style: AppText.counter.copyWith(color: c.tx),
              ),
            ),
            SizedBox(width: 50, child: _change(l10n, c)),
          ],
        ),
      ),
    );
  }

  Widget _bar(AppPalette c) {
    final range = usualWeeklySets(muscle);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        double at(double sets) => (sets / scale).clamp(0.0, 1.0) * width;
        return SizedBox(
          height: 10,
          child: Stack(
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: c.seg,
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                  ),
                ),
              ),
              if (range case (final low, final high))
                Positioned(
                  left: at(low.toDouble()),
                  width: at(high.toDouble()) - at(low.toDouble()),
                  top: 0,
                  bottom: 0,
                  child: ColoredBox(color: c.ac.withValues(alpha: 0.16)),
                ),
              Positioned(
                left: 0,
                top: 1,
                bottom: 1,
                width: at(perWeek),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: c.ac,
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _change(AppLocalizations l10n, AppPalette c) {
    final delta = (perWeek - before) * 10;
    final rounded = delta.round() / 10;
    final text = rounded == 0
        ? '±0'
        : '${rounded > 0 ? '+' : '−'}'
              '${formatSets(rounded.abs(), l10n.localeName)}';
    return Text(
      text,
      textAlign: TextAlign.right,
      maxLines: 1,
      style: AppText.caption.copyWith(color: c.mu),
    );
  }
}
