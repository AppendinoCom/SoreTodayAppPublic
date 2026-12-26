import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/equipment_glyph.dart';
import '../common/stats/muscle_labels.dart';
import '../common/stats/stats_widgets.dart';

/// What an exercise is done with: each piece of equipment with its
/// drawing.
class ExerciseEquipmentLine extends StatelessWidget {
  const ExerciseEquipmentLine(this.equipment, {super.key});

  final List<String> equipment;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return Semantics(
      label: l10n.libFilterEquipment,
      child: Wrap(
        spacing: 16,
        runSpacing: 6,
        children: [
          for (final id in equipment)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                EquipmentGlyph(id, color: c.mu, size: 18),
                const SizedBox(width: 6),
                Text(
                  equipmentLabel(l10n, id),
                  style: AppText.secondary.copyWith(color: c.mu),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// How to do an exercise, step by step. Opens whole for an exercise the
/// lifter has not trained; one they know shows the first steps and the
/// rest on request.
class ExerciseStepsSection extends StatefulWidget {
  const ExerciseStepsSection({
    required this.steps,
    required this.startsOpen,
    super.key,
  });

  final List<String> steps;
  final bool startsOpen;

  @override
  State<ExerciseStepsSection> createState() => _ExerciseStepsSectionState();
}

class _ExerciseStepsSectionState extends State<ExerciseStepsSection> {
  static const _shownClosed = 2;
  late var _isOpen = widget.startsOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final steps = widget.steps;
    final canClose = steps.length > _shownClosed + 1;
    final shown = _isOpen || !canClose ? steps.length : _shownClosed;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(l10n.libSteps, detail: l10n.libStepCount(steps.length)),
        StatsCard(
          padding: const EdgeInsets.fromLTRB(14, 14, 16, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (index, step) in steps.take(shown).indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 22,
                        height: 22,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: c.acl,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${index + 1}',
                          style: AppText.caption.copyWith(
                            color: c.acd,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            step,
                            style: AppText.bodySm.copyWith(color: c.tx),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              if (canClose)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: () => setState(() => _isOpen = !_isOpen),
                    child: Text(
                      _isOpen
                          ? l10n.exShowLess
                          : l10n.exShowAllNotes(steps.length),
                    ),
                  ),
                )
              else
                const SizedBox(height: 2),
            ],
          ),
        ),
      ],
    );
  }
}
