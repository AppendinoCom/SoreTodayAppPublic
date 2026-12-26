import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../app/theme.dart';
import '../../domain/gym/equipment_catalogue.dart';
import '../../domain/gym/gym.dart';
import '../../domain/settings/app_prefs.dart';
import '../../domain/settings/weight_unit.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/formatting.dart';
import '../common/choices/check_rows.dart';
import 'gym_bands_body.dart';
import 'gym_weight_list_body.dart';
import 'gym_weights_logic.dart';

String weightKindLabel(AppLocalizations l10n, WeightKind kind) =>
    switch (kind) {
      WeightKind.dumbbells => l10n.gymWeightDumbbells,
      WeightKind.kettlebells => l10n.gymWeightKettlebells,
      WeightKind.plates => l10n.gymWeightPlates,
      WeightKind.stack => l10n.gymWeightStack,
      WeightKind.bands => l10n.gymWeightBands,
      WeightKind.none => '',
    };

/// What the gym has of [kind], in one line.
String weightKindSummary(
  AppLocalizations l10n,
  WeightUnit unit,
  GymWeights weights,
  WeightKind kind,
  PlatesConfig settings,
) {
  String w(num kg) => gymWeight(l10n, unit, kg);
  switch (kind) {
    case WeightKind.dumbbells || WeightKind.kettlebells:
      final list = tickedWeights(weights, kind);
      if (list.isEmpty) return l10n.gymWeightsSummary(0, '–', '–');
      final text = l10n.gymWeightsSummary(
        list.length,
        w(list.first),
        w(list.last),
      );
      final usual = kind == WeightKind.dumbbells
          ? weights.dumbbells == null
          : weights.kettlebells == null;
      if (usual) return '${l10n.gymWeightsUsual} · $text';
      final bells = kind == WeightKind.kettlebells
          ? kettlebellTotal(weights)
          : null;
      return bells == null || bells == list.length
          ? text
          : '$text · ${l10n.gymKettlebellCount(bells)}';
    case WeightKind.plates:
      final plates = weights.plates;
      if (plates == null) return l10n.gymPlatesFromSettings;
      return '${w(plates.barWeight)} · ${plates.plates.map((p) => formatNumber(unit.fromKg(p), l10n.localeName)).join(' · ')}';
    case WeightKind.stack:
      final stack = weights.stackOrUsual;
      return l10n.gymStackSummary(w(stack.min), w(stack.max), w(stack.step));
    case WeightKind.bands:
      return bandsSummary(l10n, weights);
    case WeightKind.none:
      return '';
  }
}

/// Lets the lifter say which weights of [kind] the gym has; gives back
/// the changed weights, or `null` when they closed it untouched.
Future<GymWeights?> showGymWeightsSheet(
  BuildContext context, {
  required WeightKind kind,
  required GymWeights weights,
  required WeightUnit unit,
  required PlatesConfig settings,
}) => showModalBottomSheet<GymWeights>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  backgroundColor: context.c.card,
  useSafeArea: true,
  builder: (context) => _WeightsSheet(
    kind: kind,
    initial: weights,
    unit: unit,
    settings: settings,
  ),
);

class _WeightsSheet extends StatefulWidget {
  const _WeightsSheet({
    required this.kind,
    required this.initial,
    required this.unit,
    required this.settings,
  });

  final WeightKind kind;
  final GymWeights initial;
  final WeightUnit unit;
  final PlatesConfig settings;

  @override
  State<_WeightsSheet> createState() => _WeightsSheetState();
}

class _WeightsSheetState extends State<_WeightsSheet> {
  late var _weights = widget.initial;

  void _set(GymWeights weights) {
    HapticFeedback.selectionClick();
    setState(() => _weights = weights);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
              child: Text(
                weightKindLabel(l10n, widget.kind),
                style: AppText.section.copyWith(color: c.tx),
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: switch (widget.kind) {
                  WeightKind.plates => _PlatesBody(
                    weights: _weights,
                    unit: widget.unit,
                    settings: widget.settings,
                    onChanged: _set,
                  ),
                  WeightKind.stack => _StackBody(
                    weights: _weights,
                    unit: widget.unit,
                    onChanged: _set,
                  ),
                  WeightKind.bands => GymBandsBody(
                    weights: _weights,
                    unit: widget.unit,
                    onChanged: _set,
                  ),
                  _ => WeightListBody(
                    kind: widget.kind,
                    weights: _weights,
                    unit: widget.unit,
                    onChanged: _set,
                  ),
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: Row(
                children: [
                  TextButton(
                    key: const Key('gym_weights_usual'),
                    onPressed: () => _set(usualWeights(_weights, widget.kind)),
                    child: Text(
                      widget.kind == WeightKind.bands
                          ? l10n.gymBandsClear
                          : l10n.gymWeightsUseUsual,
                    ),
                  ),
                  const SizedBox(width: 12),
                  // The theme makes filled buttons as wide as they may be.
                  Expanded(
                    child: FilledButton(
                      key: const Key('gym_weights_done'),
                      onPressed: () => Navigator.of(context).pop(_weights),
                      child: Text(l10n.gymWeightsDone),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The bar and plate sizes: the lifter's settings, or the gym's own.
class _PlatesBody extends StatelessWidget {
  const _PlatesBody({
    required this.weights,
    required this.unit,
    required this.settings,
    required this.onChanged,
  });

  final GymWeights weights;
  final WeightUnit unit;
  final PlatesConfig settings;
  final ValueChanged<GymWeights> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final own = weights.plates;
    final shown = own ?? settings;
    void setPlates(PlatesConfig? plates) =>
        onChanged(weights.copyWith(plates: () => plates));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SwitchListTile.adaptive(
          key: const Key('gym_plates_own'),
          contentPadding: EdgeInsets.zero,
          value: own != null,
          title: Text(
            l10n.gymPlatesOwn,
            style: AppText.bodyLg.copyWith(color: c.tx),
          ),
          subtitle: Text(
            l10n.gymPlatesOwnHint,
            style: AppText.caption.copyWith(color: c.mu),
          ),
          onChanged: (on) => setPlates(on ? settings : null),
        ),
        if (own != null) ...[
          const SizedBox(height: 8),
          _NumberRow(
            label: l10n.gymPlatesBar,
            kilograms: shown.barWeight,
            step: unit == WeightUnit.kg ? 2.5 : 5 / 2.20462,
            unit: unit,
            onChanged: (kg) => setPlates(shown.copyWith(barWeight: kg)),
          ),
          const SizedBox(height: 14),
          Text(
            l10n.gymPlatesSizes,
            style: AppText.secondary.copyWith(color: c.mu),
          ),
          const SizedBox(height: 8),
          CheckRows<double>(
            keyPrefix: 'gym_plate',
            values: weightChoices(WeightKind.plates, unit),
            isOn: shown.hasPlate,
            labelOf: (kg) => gymWeight(l10n, unit, kg),
            onTap: (kg) => setPlates(toggledPlate(shown, kg)),
          ),
        ],
      ],
    );
  }
}

/// A machine stack: lightest, heaviest and step.
class _StackBody extends StatelessWidget {
  const _StackBody({
    required this.weights,
    required this.unit,
    required this.onChanged,
  });

  final GymWeights weights;
  final WeightUnit unit;
  final ValueChanged<GymWeights> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final stack = weights.stackOrUsual;
    final step = unit == WeightUnit.kg ? 2.5 : 5 / 2.20462;
    void set({num? min, num? max, num? by}) {
      final next = WeightStack(
        min: min ?? stack.min,
        max: max ?? stack.max,
        step: by ?? stack.step,
      );
      if (next.max <= next.min || next.step <= 0) return;
      onChanged(weights.copyWith(stack: () => next));
    }

    return Column(
      children: [
        _NumberRow(
          label: l10n.gymStackFrom,
          kilograms: stack.min,
          step: step,
          unit: unit,
          onChanged: (kg) => set(min: kg),
        ),
        _NumberRow(
          label: l10n.gymStackTo,
          kilograms: stack.max,
          step: step * 2,
          unit: unit,
          onChanged: (kg) => set(max: kg),
        ),
        _NumberRow(
          label: l10n.gymStackStep,
          kilograms: stack.step,
          step: step / 2,
          unit: unit,
          onChanged: (kg) => set(by: kg),
        ),
      ],
    );
  }
}

/// A weight with a minus and a plus.
class _NumberRow extends StatelessWidget {
  const _NumberRow({
    required this.label,
    required this.kilograms,
    required this.step,
    required this.unit,
    required this.onChanged,
  });

  final String label;
  final num kilograms;
  final double step;
  final WeightUnit unit;
  final ValueChanged<num> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    num rounded(num kg) => (kg * 1000).round() / 1000;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: AppText.bodyLg.copyWith(color: c.tx)),
          ),
          IconButton(
            icon: const Icon(Icons.remove_rounded),
            onPressed: kilograms - step < 0
                ? null
                : () => onChanged(rounded(kilograms - step)),
          ),
          SizedBox(
            width: 76,
            child: Text(
              gymWeight(l10n, unit, kilograms),
              textAlign: TextAlign.center,
              style: AppText.bodyLg.copyWith(color: c.tx),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.add_rounded),
            onPressed: () => onChanged(rounded(kilograms + step)),
          ),
        ],
      ),
    );
  }
}
