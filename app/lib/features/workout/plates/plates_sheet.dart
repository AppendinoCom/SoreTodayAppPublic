import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../data/gym_providers.dart';
import '../../../data/prefs_provider.dart';
import '../../../domain/gym/load_grid.dart';
import '../../../domain/plates/plates_calculator.dart';
import '../../../domain/settings/app_prefs.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/formatting.dart';
import '../../common/sentence_case.dart';
import '../../common/unit_text.dart';
import '../tips/tip_text.dart';
import '../workout_widgets.dart';
import 'bar_drawing.dart';

/// Shows how to load [weight] (kilograms) of [exerciseName] on its [bar]
/// with the lifter's plates. Where the weight cannot be loaded, the sheet
/// offers the loadable weights around it; choosing one calls [onUse] with
/// it (kilograms) and shows its plates.
Future<void> showPlatesSheet(
  BuildContext context, {
  required String exerciseName,
  required BarKind bar,
  required num weight,
  ValueChanged<double>? onUse,
}) => showAppSheet<void>(
  context,
  (context) => PlatesSheet(
    exerciseName: exerciseName,
    bar: bar,
    weight: weight,
    onUse: onUse,
  ),
);

class PlatesSheet extends ConsumerStatefulWidget {
  const PlatesSheet({
    required this.exerciseName,
    required this.bar,
    required this.weight,
    this.onUse,
    super.key,
  });

  final String exerciseName;
  final BarKind bar;
  final num weight;
  final ValueChanged<double>? onUse;

  @override
  ConsumerState<PlatesSheet> createState() => _PlatesSheetState();
}

class _PlatesSheetState extends ConsumerState<PlatesSheet> {
  late double _target = widget.weight.toDouble();

  void _use(double kilograms) {
    widget.onUse?.call(kilograms);
    setState(() => _target = kilograms);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final prefs = ref.watch(prefsProvider).value ?? const AppPrefs();
    final locale = l10n.localeName;
    String shown(num kilograms) =>
        weightLabel(kilograms, prefs.weightUnit, locale);
    // The plates of the gym trained at, when it has its own.
    final loading = PlateLoading.of(
      widget.bar,
      platesAt(ref.watch(activeGymProvider), prefs.plates),
    );
    // A weight typed in pounds comes back a few grams off the load it was
    // shown as: what reads the same on the screen is the same weight.
    final nearest = loading.nearest(_target);
    final result = breakDownPlates(
      shown(nearest) == shown(_target) ? nearest : _target,
      loading: loading,
      unit: prefs.weightUnit,
    );
    final sideKg = (result.loadedKg - result.barKg) / result.sides;
    final barLabel = '${barName(l10n, widget.bar)} ${shown(result.barKg)}';
    return SheetFrame(
      title: l10n.plateTitle,
      subtitle: widget.exerciseName,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!result.isExact)
              _NotExact(result: result, shown: shown, onUse: _use),
            Text(
              shown(result.loadedKg),
              style: AppText.big.copyWith(
                color: c.tx,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 2),
            Text(
              result.isBarOnly
                  ? barLabel
                  : l10n.plateSum(barLabel, shown(sideKg)),
              style: AppText.secondary.copyWith(color: c.mu),
            ),
            const SizedBox(height: 12),
            BarDrawing(
              perSide: result.perSide,
              isShort: widget.bar == BarKind.dumbbell,
            ),
            const SizedBox(height: 12),
            Text(
              (widget.bar == BarKind.dumbbell
                      ? l10n.platePerSideDumbbell
                      : l10n.platePerSide)
                  .upperIn(context),
              style: AppText.eyebrow.copyWith(color: c.mu),
            ),
            const SizedBox(height: 8),
            if (result.isBarOnly)
              Text(l10n.plateNone, style: AppText.bodySm.copyWith(color: c.mu))
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final plates in result.perSide)
                    _PlateChip(
                      plates: plates,
                      label: l10n.plateCount(
                        plates.count,
                        '${formatNumber(result.shown(plates.plate), locale)} '
                        '${prefs.weightUnit.shownIn(locale)}',
                      ),
                    ),
                ],
              ),
            const SizedBox(height: 4),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                key: const Key('plates_settings'),
                style: TextButton.styleFrom(
                  foregroundColor: c.mu,
                  padding: EdgeInsets.zero,
                  visualDensity: VisualDensity.compact,
                ),
                // Opens above the sheet; back here the sheet counts again.
                onPressed: () => context.push(platesSettingsRoute),
                icon: const Icon(Icons.tune_rounded, size: 18),
                label: Text(l10n.plateChangeSettings),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Says that the weight asked for cannot be loaded, and offers the
/// loadable weights under and over it.
class _NotExact extends StatelessWidget {
  const _NotExact({
    required this.result,
    required this.shown,
    required this.onUse,
  });

  final PlateBreakdown result;
  final String Function(num kilograms) shown;
  final ValueChanged<double> onUse;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final target = shown(result.targetKg);
    final isUnderBar = result.targetKg < result.barKg;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.aml,
        borderRadius: BorderRadius.circular(AppRadii.option),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isUnderBar
                ? l10n.plateUnderBar(target)
                : l10n.plateNotExact(target),
            style: AppText.bodySm.copyWith(color: c.tx),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final kilograms in [result.belowKg, result.aboveKg])
                if (kilograms != null)
                  ActionPill(
                    label: l10n.plateUse(shown(kilograms)),
                    color: c.ac,
                    isFilled: true,
                    onTap: () => onUse(kilograms),
                  ),
            ],
          ),
        ],
      ),
    );
  }
}

/// So many plates of one size, with the colour they have in the drawing.
class _PlateChip extends StatelessWidget {
  const _PlateChip({required this.plates, required this.label});

  final PlateCount plates;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      height: 34,
      padding: const EdgeInsets.only(left: 10, right: 14),
      decoration: BoxDecoration(
        color: c.seg,
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 18,
            decoration: BoxDecoration(
              color: plateColor(c, plates.plate),
              borderRadius: BorderRadius.circular(2.5),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: AppText.secondary.copyWith(
              color: c.tx,
              fontWeight: FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
