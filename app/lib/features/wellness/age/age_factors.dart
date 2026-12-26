import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../domain/wellness/biological_age.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/stats/stats_widgets.dart';
import 'age_text.dart';

/// *What moves it* (board A2–A4): each factor with data, biggest first,
/// with its years and a bar from the middle (teal takes years off, amber
/// adds); then the sum; then the factors left out and what they need.
class AgeFactorsCard extends StatelessWidget {
  const AgeFactorsCard({required this.age, super.key});

  final BiologicalAge age;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final estimate = age.estimate;
    final rows = <Widget>[
      for (final f in age.factors) _FactorRow(factor: f, age: age.age),
      for (final kind in age.leftOut) _LeftOutRow(kind: kind, age: age),
    ];
    return StatsCard(
      key: const Key('biological_age_factors'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, row) in rows.indexed) ...[
            if (i > 0) Divider(height: 24, color: c.divider),
            row,
          ],
          if (estimate != null) ...[
            Divider(height: 28, color: c.divider),
            Row(
              children: [
                Expanded(
                  child: Text(
                    sumText(l10n, age),
                    style: AppText.secondary.copyWith(color: c.mu),
                  ),
                ),
                Text(
                  '= ${yearsText(l10n, estimate)}',
                  key: const Key('biological_age_sum'),
                  style: AppText.cardTitle.copyWith(color: c.tx),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _FactorRow extends StatelessWidget {
  const _FactorRow({required this.factor, required this.age});

  final AgeFactor factor;
  final int? age;

  /// Years that fill half the bar.
  static const _full = 3.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final off = factor.years < 0;
    final color = off ? c.ac : c.am;
    final share = (factor.years.abs() / _full).clamp(0.0, 1.0) / 2;
    return Column(
      key: Key('age_factor_${factor.kind.name}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(
              child: Text(
                factorName(l10n, factor.kind),
                style: AppText.bodySm.copyWith(
                  color: c.tx,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              signedYears(l10n, factor.years),
              key: Key('age_factor_${factor.kind.name}_years'),
              style: AppText.cardTitle.copyWith(color: off ? c.acd : c.am),
            ),
            Text(' ${l10n.baYr}', style: AppText.caption.copyWith(color: c.mu)),
          ],
        ),
        Text(
          factorInput(l10n, factor, age),
          style: AppText.secondary.copyWith(color: c.mu),
        ),
        const SizedBox(height: 7),
        SizedBox(
          height: 8,
          child: Stack(
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: c.seg,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              Positioned.fill(
                child: FractionallySizedBox(
                  alignment: off ? Alignment.centerRight : Alignment.centerLeft,
                  widthFactor: 0.5,
                  child: FractionallySizedBox(
                    alignment: off
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    widthFactor: share * 2,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LeftOutRow extends StatelessWidget {
  const _LeftOutRow({required this.kind, required this.age});

  final AgeFactorKind kind;
  final BiologicalAge age;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return Column(
      key: Key('age_factor_${kind.name}_left_out'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                factorName(l10n, kind),
                style: AppText.bodySm.copyWith(
                  color: c.mu,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(l10n.baLeftOut, style: AppText.caption.copyWith(color: c.mu)),
          ],
        ),
        Text(
          factorNeeds(l10n, age, kind),
          style: AppText.secondary.copyWith(color: c.mu),
        ),
      ],
    );
  }
}
