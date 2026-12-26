import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../data/prefs_provider.dart';
import '../../data/providers.dart';
import '../../domain/health/body_trend.dart';
import '../../domain/settings/app_prefs.dart';
import '../../domain/week_plan/calendar_day.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/formatting.dart';
import '../program/run_widgets.dart';
import '../progress/overview/mini_charts.dart';
import '../progress/progress_providers.dart';
import 'body_weight_text.dart';

/// Body fat, lean mass and fat mass as small trends of the last three
/// months, under the weight. A value with no data is left out, and the
/// whole card when there is none.
class CompositionCard extends ConsumerWidget {
  const CompositionCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final unit =
        (ref.watch(prefsProvider).value ?? const AppPrefs()).weightUnit;
    final today = CalendarDay.of(ref.watch(clockProvider)());
    final locale = l10n.localeName;
    String percent(double value) =>
        '${formatNumber((value * 10).round() / 10, locale)} %';
    String points(double value) {
      final rounded = (value * 10).round() / 10;
      final sign = rounded > 0 ? '+' : (rounded < 0 ? '−' : '±');
      return '$sign${formatNumber(rounded.abs(), locale)} %';
    }

    String mass(double kg) => bodyWeightLabel(l10n, unit, kg);
    String massChange(double kg) => weightChangeLabel(l10n, unit, kg);
    final rows = [
      ?_row(
        key: 'body_fat',
        title: l10n.hbBodyFat,
        trend: bodyTrend(ref.watch(bodyFatProvider), today: today),
        value: percent,
        change: points,
      ),
      ?_row(
        key: 'lean_mass',
        title: l10n.hbLeanMass,
        trend: bodyTrend(ref.watch(leanMassProvider), today: today),
        value: mass,
        change: massChange,
      ),
      ?_row(
        key: 'fat_mass',
        title: l10n.hbFatMass,
        hint: l10n.hbFatMassHint,
        trend: bodyTrend(ref.watch(fatMassProvider), today: today),
        value: mass,
        change: massChange,
      ),
    ];
    if (rows.isEmpty) return const SizedBox.shrink();
    return Column(
      key: const Key('body_composition'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 22, 4, 8),
          child: Text(
            l10n.hbComposition,
            style: AppText.section.copyWith(color: c.tx),
          ),
        ),
        SurfaceCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (final (index, row) in rows.indexed) ...[
                if (index > 0) Divider(height: 1, indent: 16, color: c.divider),
                _TrendRow(row: row, today: today),
              ],
            ],
          ),
        ),
      ],
    );
  }

  _Row? _row({
    required String key,
    required String title,
    String? hint,
    required BodyTrend? trend,
    required String Function(double) value,
    required String Function(double) change,
  }) => trend == null
      ? null
      : _Row(
          key,
          title,
          hint,
          trend,
          value(trend.latest.value),
          switch (trend.change) {
            final delta? => change(delta),
            null => null,
          },
        );
}

class _Row {
  const _Row(
    this.key,
    this.title,
    this.hint,
    this.trend,
    this.value,
    this.change,
  );

  final String key;
  final String title;
  final String? hint;
  final BodyTrend trend;
  final String value;
  final String? change;
}

class _TrendRow extends StatelessWidget {
  const _TrendRow({required this.row, required this.today});

  final _Row row;
  final CalendarDay today;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final change = row.change;
    final hint = row.hint;
    return Padding(
      key: Key('composition_${row.key}'),
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(row.title, style: AppText.bodySm.copyWith(color: c.mu)),
                const SizedBox(height: 2),
                Text(
                  row.value,
                  style: AppText.cardTitleSm.copyWith(color: c.tx),
                ),
                Text(
                  !row.trend.isRecent
                      ? l10n.hbNoneRecent(
                          weighInDay(l10n, row.trend.latest.day, today),
                        )
                      : change == null
                      ? weighInDay(l10n, row.trend.latest.day, today)
                      : l10n.hbChangeSince(
                          change,
                          weighInDay(l10n, row.trend.first.day, today),
                        ),
                  style: AppText.caption.copyWith(color: c.mu),
                ),
                if (hint != null)
                  Text(hint, style: AppText.caption.copyWith(color: c.li)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Sparkline(
            values: row.trend.values,
            color: c.pu,
            width: 88,
            height: 36,
          ),
        ],
      ),
    );
  }
}
