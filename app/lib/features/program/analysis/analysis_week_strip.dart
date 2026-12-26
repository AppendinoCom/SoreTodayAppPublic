import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../domain/analysis/plan_analysis.dart';
import 'analysis_text.dart';

/// The weeks of a program side by side: each a bar as tall as its weekly
/// sets, lighter weeks pale, the week on show outlined. A tap picks a
/// week.
class AnalysisWeekStrip extends StatelessWidget {
  const AnalysisWeekStrip({
    required this.volumes,
    required this.statuses,
    required this.selected,
    required this.onSelect,
    required this.words,
    super.key,
  });

  final List<WeekVolume> volumes;

  /// The worst status of each week, in order.
  final List<CheckStatus> statuses;

  /// The index of the week on show.
  final int selected;
  final ValueChanged<int> onSelect;
  final AnalysisWords words;

  static const _barHeight = 72.0;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final most = volumes.fold(0.0, (m, v) => v.sets > m ? v.sets : m);
    return SizedBox(
      height: _barHeight + 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: volumes.length,
        separatorBuilder: (_, _) => const SizedBox(width: 6),
        itemBuilder: (context, index) {
          final volume = volumes[index];
          final isSelected = index == selected;
          final share = most <= 0 ? 0.0 : volume.sets / most;
          final (statusColor, _) = statusColors(context, statuses[index]);
          return GestureDetector(
            key: Key('analysis_week_${index + 1}'),
            behavior: HitTestBehavior.opaque,
            onTap: () => onSelect(index),
            child: Container(
              width: 40,
              padding: const EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(
                color: isSelected ? c.acl : null,
                borderRadius: BorderRadius.circular(AppRadii.field),
              ),
              child: Column(
                children: [
                  Text(
                    words.number(volume.sets),
                    style: AppText.caption.copyWith(
                      color: isSelected ? c.acd : c.mu,
                      fontSize: 10,
                    ),
                  ),
                  const SizedBox(height: 2),
                  SizedBox(
                    height: _barHeight - 14,
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: FractionallySizedBox(
                        heightFactor: share.clamp(0.04, 1.0),
                        child: Container(
                          width: 18,
                          decoration: BoxDecoration(
                            color: volume.kind.isEasy
                                ? c.ac.withValues(alpha: 0.35)
                                : c.ac,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    words.l10n.anWeekShort('${volume.weekNumber}'),
                    style: AppText.caption.copyWith(
                      color: isSelected ? c.acd : c.tx,
                      fontWeight: isSelected ? FontWeight.w600 : null,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: statusColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
