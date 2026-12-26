import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../domain/progression/estimated_max.dart';
import '../../domain/settings/weight_unit.dart';
import '../../domain/stats/exercise_sessions.dart';
import '../../domain/tips/weight_grid.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/formatting.dart' show formatDay, formatNumber, parseNumber;
import '../common/stats/stats_format.dart';
import '../common/stats/stats_widgets.dart';
import '../common/unit_text.dart';

/// The estimated one-rep max of an exercise: the best eligible set, named
/// with its day, and a calculator for any weight × reps with the loads it
/// means for 1 to 12 reps. Its curve over time is the first measure of
/// the progress card.
class ExerciseOneRepMaxCard extends StatefulWidget {
  const ExerciseOneRepMaxCard({
    required this.sessions,
    required this.unit,
    required this.grid,
    super.key,
  });

  /// Oldest first.
  final List<ExerciseSession> sessions;
  final WeightUnit unit;

  /// The weights the table rounds to: what the gym can load for the
  /// exercise, on the lifter's picked step (`weightGridFor`).
  final WeightGrid grid;

  @override
  State<ExerciseOneRepMaxCard> createState() => _ExerciseOneRepMaxCardState();
}

class _ExerciseOneRepMaxCardState extends State<ExerciseOneRepMaxCard> {
  late final EstimatedMax? _best = bestEstimatedMax(widget.sessions);
  late bool _isOpen = _best == null;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final unit = widget.unit;
    final best = _best;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(l10n.ormTitle),
        StatsCard(
          padding: const EdgeInsets.fromLTRB(16, 14, 8, 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (best == null)
                Padding(
                  padding: const EdgeInsets.only(right: 8, bottom: 4),
                  child: Text(
                    l10n.ormNone,
                    style: AppText.secondary.copyWith(color: c.mu),
                  ),
                )
              else
                _Best(best: best, unit: unit),
              Padding(
                padding: const EdgeInsets.only(top: 4, right: 8),
                child: Text(
                  l10n.ormCap,
                  style: AppText.caption.copyWith(color: c.li),
                ),
              ),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                  ),
                  onPressed: () => setState(() => _isOpen = !_isOpen),
                  icon: Icon(
                    _isOpen
                        ? Icons.expand_less_rounded
                        : Icons.calculate_outlined,
                    size: 20,
                  ),
                  label: Text(l10n.ormCalculator),
                ),
              ),
              if (_isOpen)
                Padding(
                  padding: const EdgeInsets.only(right: 8, bottom: 10),
                  child: OneRepMaxCalculator(
                    unit: unit,
                    grid: widget.grid,
                    weight: best?.weight,
                    reps: best?.reps,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The best estimate, big, and the set it comes from; a tap opens that
/// workout.
class _Best extends StatelessWidget {
  const _Best({required this.best, required this.unit});

  final EstimatedMax best;
  final WeightUnit unit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final locale = l10n.localeName;
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadii.option),
      onTap: () => context.push(historyWorkoutRoute(best.workoutId)),
      child: Padding(
        padding: const EdgeInsets.only(right: 8, bottom: 2),
        child: Row(
          children: [
            Icon(Icons.bolt_rounded, color: c.am, size: 26),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    formatEstimate(best.estimate, unit, locale),
                    style: AppText.detailTitle.copyWith(
                      color: c.tx,
                      fontSize: 24,
                    ),
                  ),
                  Text(
                    l10n.ormFrom(
                      formatWeight(best.weight, unit, locale),
                      best.reps,
                      formatDay(best.at, locale),
                    ),
                    style: AppText.secondary.copyWith(color: c.mu),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: c.li),
          ],
        ),
      ),
    );
  }
}

/// Weight × reps in, the one-rep max and the loads for 1 to 12 reps out.
/// Weights are typed in the lifter's [unit] and rounded to its steps.
class OneRepMaxCalculator extends StatefulWidget {
  const OneRepMaxCalculator({
    required this.unit,
    required this.grid,
    this.weight,
    this.reps,
    super.key,
  });

  final WeightUnit unit;

  /// See [ExerciseOneRepMaxCard.grid].
  final WeightGrid grid;

  /// What the fields start with, in kilograms.
  final double? weight;
  final int? reps;

  @override
  State<OneRepMaxCalculator> createState() => _OneRepMaxCalculatorState();
}

class _OneRepMaxCalculatorState extends State<OneRepMaxCalculator> {
  late final TextEditingController _weight;
  late final TextEditingController _reps = TextEditingController(
    text: widget.reps?.toString() ?? '',
  );
  var _hasWeight = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_hasWeight) return;
    _hasWeight = true;
    final weight = widget.weight;
    _weight = TextEditingController(
      text: weight == null
          ? ''
          : formatNumber(
              widget.unit.fromKg(weight),
              AppLocalizations.of(context).localeName,
            ),
    );
  }

  @override
  void dispose() {
    _weight.dispose();
    _reps.dispose();
    super.dispose();
  }

  double? get _oneRepMax {
    final weight = parseNumber(_weight.text);
    final reps = int.tryParse(_reps.text.trim());
    if (weight == null || reps == null) return null;
    return oneRepMaxOf(widget.unit.toKg(weight), reps);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final locale = l10n.localeName;
    final unit = widget.unit;
    final max = _oneRepMax;
    final reps = int.tryParse(_reps.text.trim()) ?? 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: _Field(
                key: const ValueKey('orm.weight'),
                controller: _weight,
                label: l10n.ormWeight(unit.shownIn(l10n.localeName)),
                isDecimal: true,
                onChanged: () => setState(() {}),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _Field(
                key: const ValueKey('orm.reps'),
                controller: _reps,
                label: l10n.ormReps,
                onChanged: () => setState(() {}),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          max != null
              ? l10n.ormResult(formatEstimate(max, unit, locale))
              : reps > 12
              ? l10n.ormCap
              : l10n.ormResult('–'),
          style: AppText.cardTitle.copyWith(color: max == null ? c.mu : c.acd),
        ),
        if (max != null) ...[
          const SizedBox(height: 10),
          Text(
            l10n.ormTable,
            style: AppText.caption.copyWith(
              color: c.mu,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          _LoadTable(loads: loadTable(max, widget.grid), unit: unit),
        ],
      ],
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.controller,
    required this.label,
    required this.onChanged,
    this.isDecimal = false,
    super.key,
  });

  final TextEditingController controller;
  final String label;
  final VoidCallback onChanged;
  final bool isDecimal;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    onChanged: (_) => onChanged(),
    keyboardType: TextInputType.numberWithOptions(decimal: isDecimal),
    inputFormatters: [
      FilteringTextInputFormatter.allow(
        isDecimal ? RegExp(r'[0-9.,]') : RegExp(r'[0-9]'),
      ),
    ],
    decoration: InputDecoration(labelText: label, isDense: true),
  );
}

/// Twelve rows in three columns: `5× 85 kg`.
class _LoadTable extends StatelessWidget {
  const _LoadTable({required this.loads, required this.unit});

  final List<LoadForReps> loads;
  final WeightUnit unit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final locale = l10n.localeName;
    const columns = 3;
    final rows = (loads.length / columns).ceil();
    return Column(
      children: [
        for (var row = 0; row < rows; row++)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              children: [
                for (var column = 0; column < columns; column++)
                  Expanded(
                    child: switch (row + column * rows) {
                      final index when index < loads.length => _Load(
                        reps: l10n.ormRepsShort(loads[index].reps),
                        weight: formatWeight(loads[index].weight, unit, locale),
                        color: c,
                      ),
                      _ => const SizedBox.shrink(),
                    },
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Load extends StatelessWidget {
  const _Load({required this.reps, required this.weight, required this.color});

  final String reps;
  final String weight;
  final AppPalette color;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      SizedBox(
        width: 30,
        child: Text(reps, style: AppText.caption.copyWith(color: color.mu)),
      ),
      Flexible(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            weight,
            maxLines: 1,
            style: AppText.secondary.copyWith(
              color: color.tx,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
    ],
  );
}
