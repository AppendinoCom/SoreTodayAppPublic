import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../domain/settings/weight_unit.dart';
import '../../../domain/wellness/biomarker_tile.dart';
import '../../../domain/wellness/biomarkers.dart';
import '../../../domain/wellness/night_sleep.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../wellness_text.dart';
import 'biomarker_text.dart';
import 'range_strip.dart';

/// The Biomarkers section of the Wellness tab (docs/WELLNESS.md part 8,
/// board B1): a tile a marker with the latest value, the 7-day average and
/// the dot on the normal range; a tap opens the marker's trend page.
class BiomarkersSection extends StatelessWidget {
  const BiomarkersSection({
    required this.tiles,
    required this.night,
    required this.unit,
    super.key,
  });

  final List<BiomarkerTile> tiles;

  /// The main sleep of the day looked at, for the line over the tiles.
  final NightSleep? night;
  final WeightUnit unit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final night = this.night;
    final rows = <Widget>[];
    for (var i = 0; i < tiles.length; i += 2) {
      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _Tile(tile: tiles[i], unit: unit),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: i + 1 < tiles.length
                      ? _Tile(tile: tiles[i + 1], unit: unit)
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return Column(
      key: const Key('wellness_biomarkers'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                l10n.wlBiomarkers,
                style: AppText.section.copyWith(color: c.tx),
              ),
              const SizedBox(width: 12),
              // Long times or large text wrap instead of overflowing.
              if (night != null)
                Expanded(
                  child: Text(
                    l10n.wlLastNight(
                      clockText(context, night.start),
                      clockText(context, night.end),
                    ),
                    textAlign: TextAlign.end,
                    style: AppText.secondary.copyWith(color: c.mu),
                  ),
                ),
            ],
          ),
        ),
        ...rows,
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.tile, required this.unit});

  final BiomarkerTile tile;
  final WeightUnit unit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final marker = tile.marker;
    final latest = tile.latest;
    final (value, suffix) = markerValueText(
      l10n,
      marker,
      tile.value,
      kind: latest.kind,
      unit: unit,
    );
    final kind = markerKindLabel(l10n, latest);
    final caption = tileCaption(l10n, tile);
    final mark = tile.mark;
    return Material(
      color: c.card,
      borderRadius: BorderRadius.circular(AppRadii.cardSm),
      child: InkWell(
        key: Key('biomarker_${marker.name}'),
        borderRadius: BorderRadius.circular(AppRadii.cardSm),
        onTap: () => context.push(
          marker.hasTrend ? markerRoute(marker) : bodyWeightRoute,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.cardSm),
            boxShadow: context.shadows.card,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        markerName(
                          l10n,
                          marker,
                          typed: latest.source == MarkerSource.typed,
                        ),
                        style: AppText.secondary.copyWith(color: c.mu),
                      ),
                    ),
                    if (kind != null)
                      Text(kind, style: AppText.caption.copyWith(color: c.li)),
                  ],
                ),
                const SizedBox(height: 6),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: value,
                        style: AppText.screenTitle.copyWith(color: c.tx),
                      ),
                      if (suffix.isNotEmpty)
                        TextSpan(
                          text: ' $suffix',
                          style: AppText.secondary.copyWith(color: c.mu),
                        ),
                      if (mark != null)
                        TextSpan(
                          text: tile.value < tile.range!.low ? ' ↓' : ' ↑',
                          style: AppText.cardTitle.copyWith(
                            color: mark == MarkerMark.worse ? c.am : c.acd,
                          ),
                        ),
                    ],
                  ),
                  key: Key('biomarker_${marker.name}_value'),
                ),
                if (marker.hasRange)
                  RangeStrip(value: tile.value, range: tile.range, mark: mark)
                else
                  const SizedBox(height: 22),
                const Spacer(),
                if (caption.isNotEmpty)
                  Text(
                    caption,
                    key: Key('biomarker_${marker.name}_caption'),
                    style: AppText.secondary.copyWith(color: c.mu),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
