import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../domain/tips/tip.dart';
import '../../../domain/workout_sheet/sheet_tips.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/effort_text.dart';
import '../set_row_slots.dart';
import 'tip_providers.dart';
import 'tip_text.dart';

/// The tip of the set to do next, as one line under its row: what to load
/// and how many reps to aim for, and in a few words why. A tap puts the
/// suggestion into the row's fields.
class SetTipLine extends ConsumerWidget {
  const SetTipLine({required this.row, super.key});

  final SetRowContext row;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workoutId = row.workoutId;
    if (workoutId == null) return const SizedBox.shrink();
    final tips = ref.watch(
      sheetTipsProvider((workoutId: workoutId, sheetKey: row.sheet.key)),
    );
    final tip = tipOfLine(tips, row.line);
    if (tip == null || !_hasTarget(tip)) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final scale = ref.watch(effortScaleProvider);
    final trend = tipTrend(tip);
    final tint = switch (trend) {
      TipTrend.up => c.gr,
      TipTrend.down => c.am,
      TipTrend.steady => c.ac,
    };
    final fill = row.fill;
    return Semantics(
      button: fill != null,
      hint: fill == null ? null : l10n.tipApply,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: fill == null ? null : () => fill(_fillOf(tip)),
        child: Padding(
          padding: const EdgeInsets.only(bottom: 2),
          child: Row(
            children: [
              _TipChip(
                label: tipTarget(
                  l10n,
                  tip,
                  row.unit,
                  rir: tipRir(row.sheet, row.line, tip),
                  scale: scale,
                  effortIsLimit: tips.easyWeek != null,
                ),
                icon: _icon(trend),
                tint: tint,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    tipReason(l10n, tip, unit: row.unit),
                    maxLines: 1,
                    style: AppText.caption.copyWith(color: c.mu),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// A weight, a time, or (from a rule, or for a bodyweight exercise
  /// without added weight) a number of reps.
  static bool _hasTarget(SetTip tip) =>
      tip.weight != null ||
      tip.seconds != null ||
      (tip.rule != null && tip.repsMin != null) ||
      (tip.repsMin != null && tip.repsMin == tip.repsMax);

  /// The weight (or time) always; the reps only where the tip names one
  /// number, a range or a minimum being something to reach, not to type.
  static SetFill _fillOf(SetTip tip) => SetFill(
    weight: tip.weight,
    reps: tip.repsMin == tip.repsMax && !tip.orMore ? tip.repsMax : null,
    seconds: tip.seconds,
  );

  static IconData _icon(TipTrend trend) => switch (trend) {
    TipTrend.up => Icons.trending_up_rounded,
    TipTrend.down => Icons.trending_down_rounded,
    TipTrend.steady => Icons.track_changes_rounded,
  };
}

/// The suggestion itself, set apart from the reason beside it.
class _TipChip extends StatelessWidget {
  const _TipChip({required this.label, required this.icon, required this.tint});

  final String label;
  final IconData icon;
  final Color tint;

  @override
  Widget build(BuildContext context) => Container(
    height: 26,
    padding: const EdgeInsets.only(left: 7, right: 10),
    decoration: BoxDecoration(
      color: tint.withValues(alpha: 0.13),
      borderRadius: BorderRadius.circular(AppRadii.pill),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: tint),
        const SizedBox(width: 5),
        Text(
          label,
          maxLines: 1,
          style: AppText.caption.copyWith(
            color: context.c.tx,
            fontWeight: FontWeight.w600,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    ),
  );
}
