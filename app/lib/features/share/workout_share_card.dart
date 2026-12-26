import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/share/share_card.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/cardio_text.dart';
import '../common/sentence_case.dart';
import '../common/stats/stats_format.dart';
import 'share_text.dart';

/// The card is laid out at this width in logical pixels and drawn at
/// [ShareFormat.width] pixels, so its type reads like the app's.
const shareCardLogicalWidth = 360.0;

/// The logical size [format] is laid out at.
Size shareCardLogicalSize(ShareFormat format) => Size(
  shareCardLogicalWidth,
  shareCardLogicalWidth * format.height / format.width,
);

/// How many output pixels a logical pixel of the card becomes.
double shareCardPixelRatio(ShareFormat format) =>
    format.width / shareCardLogicalWidth;

/// A finished workout as an image to share, in the app's own look, light
/// or dark whatever the app is in. Always exactly its logical size.
class WorkoutShareCard extends StatelessWidget {
  const WorkoutShareCard({
    required this.card,
    required this.names,
    required this.isDark,
    this.units = const ShareUnits(),
    super.key,
  });

  final ShareCard card;

  /// Exercise names by id.
  final Map<String, String> names;
  final bool isDark;
  final ShareUnits units;

  @override
  Widget build(BuildContext context) {
    final size = shareCardLogicalSize(card.format);
    return Theme(
      data: appTheme(isDark ? Brightness.dark : Brightness.light),
      child: MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.noScaling),
        child: Material(
          type: MaterialType.transparency,
          child: SizedBox.fromSize(
            size: size,
            child: _CardBody(card: card, names: names, units: units),
          ),
        ),
      ),
    );
  }
}

class _CardBody extends StatelessWidget {
  const _CardBody({
    required this.card,
    required this.names,
    required this.units,
  });

  final ShareCard card;
  final Map<String, String> names;
  final ShareUnits units;

  bool get _isStory => card.format == ShareFormat.story;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final l10n = AppLocalizations.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [c.bgTop, c.bgBottom],
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(_isStory ? 26 : 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_isStory) const SizedBox(height: 8),
            _Heading(card: card, units: units),
            SizedBox(height: _isStory ? 22 : 14),
            _Stats(card: card, units: units),
            SizedBox(height: _isStory ? 18 : 12),
            Expanded(
              child: _Rows(
                card: card,
                names: names,
                units: units,
                showRecordNames: _isStory,
              ),
            ),
            if (_isStory)
              Text(
                l10n.appName.upperIn(context),
                textAlign: TextAlign.center,
                style: AppText.eyebrow.copyWith(color: c.mu),
              ),
          ],
        ),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading({required this.card, required this.units});

  final ShareCard card;
  final ShareUnits units;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final l10n = AppLocalizations.of(context);
    final locale = l10n.localeName;
    final bodyWeight = card.bodyWeightKg;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.appName.upperIn(context),
          style: AppText.eyebrow.copyWith(color: c.acd),
        ),
        const SizedBox(height: 6),
        Text(
          card.title ?? l10n.freeWorkout,
          maxLines: card.format == ShareFormat.story ? 2 : 1,
          overflow: TextOverflow.ellipsis,
          style: AppText.detailTitle.copyWith(color: c.tx, fontSize: 24),
        ),
        const SizedBox(height: 4),
        Text(
          [
            formatLongDay(card.startedAt, locale),
            if (bodyWeight != null)
              l10n.shareCardBodyWeight(
                formatWeight(bodyWeight, units.weight, locale),
              ),
          ].join(' · '),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppText.secondary.copyWith(color: c.mu),
        ),
      ],
    );
  }
}

class _Stats extends StatelessWidget {
  const _Stats({required this.card, required this.units});

  final ShareCard card;
  final ShareUnits units;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = l10n.localeName;
    final duration = card.duration;
    final volume = card.volumeKg;
    final meters = card.meters;
    final facts = [
      (
        l10n.histDuration,
        duration == null ? '–' : formatDuration(l10n, duration),
      ),
      if (volume != null)
        (l10n.histVolume, formatVolume(volume, units.weight, locale)),
      if (meters != null)
        (l10n.histDistance, formatDistance(meters, units.distance, locale)),
      (l10n.histRecordsLabel, '${card.recordCount}'),
    ];
    return Row(
      children: [
        for (final (index, (label, value)) in facts.indexed) ...[
          if (index > 0) const SizedBox(width: 8),
          Expanded(
            child: _Stat(label: label, value: value),
          ),
        ],
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 9, 10, 9),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(AppRadii.option),
        border: Border.all(color: c.bd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              maxLines: 1,
              style: AppText.cardTitle.copyWith(
                color: c.tx,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              label.upperIn(context),
              maxLines: 1,
              style: AppText.eyebrow.copyWith(color: c.mu, fontSize: 9),
            ),
          ),
        ],
      ),
    );
  }
}

class _Rows extends StatelessWidget {
  const _Rows({
    required this.card,
    required this.names,
    required this.units,
    required this.showRecordNames,
  });

  final ShareCard card;
  final Map<String, String> names;
  final ShareUnits units;
  final bool showRecordNames;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: c.bd),
      ),
      // Clipped rather than overflowing: the domain already chose how many
      // rows fit, this only guards odd fonts.
      child: ClipRect(
        child: OverflowBox(
          alignment: Alignment.topCenter,
          maxHeight: double.infinity,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (index, row) in card.rows.indexed) ...[
                if (index > 0) Divider(height: 1, color: c.divider),
                _Row(
                  row: row,
                  name: names[row.exerciseId] ?? l10n.unknownExercise,
                  units: units,
                  showRecordNames: showRecordNames,
                ),
              ],
              if (card.moreExercises > 0) ...[
                Divider(height: 1, color: c.divider),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    l10n.shareCardMore(card.moreExercises),
                    style: AppText.secondary.copyWith(color: c.mu),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.row,
    required this.name,
    required this.units,
    required this.showRecordNames,
  });

  final ShareExerciseRow row;
  final String name;
  final ShareUnits units;
  final bool showRecordNames;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final l10n = AppLocalizations.of(context);
    final best = row.best;
    final hasRecords = row.records.isNotEmpty;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: showRecordNames ? 6 : 5),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.cardTitleSm.copyWith(color: c.tx),
                ),
                if (showRecordNames)
                  Text(
                    hasRecords
                        ? recordKindsText(l10n, row.records)
                        : row.isWarmup
                        ? l10n.warmupCount(row.setCount)
                        : l10n.shareCardSets(row.setCount),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.caption.copyWith(
                      color: hasRecords ? c.am : c.mu,
                    ),
                  ),
              ],
            ),
          ),
          if (hasRecords)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Icon(Icons.emoji_events_rounded, size: 16, color: c.am),
            ),
          if (best != null)
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 170),
              child: Text(
                bestSetText(l10n, best, units),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.right,
                style: AppText.bodySm.copyWith(
                  color: c.tx,
                  fontWeight: FontWeight.w500,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
