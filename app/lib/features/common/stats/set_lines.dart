import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../domain/model/planned_set.dart';
import '../../../domain/model/workout.dart';
import '../../../domain/settings/weight_unit.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../cardio_text.dart';
import '../effort_text.dart';
import '../formatting.dart';
import 'stats_format.dart';
import '../effort_shown.dart';

/// The round tag of a set, coloured by its kind: amber warm-up, neutral
/// working set, purple set extension.
class SetTag extends StatelessWidget {
  const SetTag({required this.type, required this.index, super.key});

  final SetType type;
  final int index;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final colors = Theme.of(context).extension<SetColors>()!;
    final (foreground, fill) = switch (type) {
      SetType.warmup => (colors.warmup, c.aml),
      SetType.working => (colors.working, c.seg),
      _ => (colors.extension, c.pul),
    };
    return Tooltip(
      message: setTypeName(AppLocalizations.of(context), type),
      child: Container(
        width: 28,
        height: 28,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: fill, shape: BoxShape.circle),
        child: Text(
          setTag(type, index),
          style: AppText.counter.copyWith(color: foreground),
        ),
      ),
    );
  }
}

/// One logged set on a line: its tag, what was done, the effort, and a
/// mark when it is a personal record. Effort is read on the lifter's
/// scale, distances in their unit.
class LoggedSetLine extends ConsumerWidget {
  const LoggedSetLine({
    required this.set,
    required this.unit,
    this.isRecord = false,
    super.key,
  });

  final LoggedSet set;
  final WeightUnit unit;
  final bool isRecord;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final l10n = AppLocalizations.of(context);
    final scale = ref.watch(effortScaleProvider);
    final distance = ref.watch(distanceUnitProvider);
    final isWarmup = set.type == SetType.warmup;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SetTag(type: set.type, index: set.index),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              formatSet(l10n, set, unit, distance: distance),
              style: AppText.bodyLg.copyWith(
                color: isWarmup ? c.mu : c.tx,
                fontWeight: isWarmup ? FontWeight.w400 : FontWeight.w500,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          if (isRecord)
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Icon(
                Icons.emoji_events_rounded,
                size: 16,
                color: c.am,
                semanticLabel: l10n.statRecord,
              ),
            ),
          if (set.rir != null && effortShown(context, ref))
            Padding(
              padding: const EdgeInsets.only(left: 10),
              child: Text(
                effortLabel(l10n, scale, set.rir!),
                style: AppText.caption.copyWith(color: c.mu),
              ),
            ),
        ],
      ),
    );
  }
}
