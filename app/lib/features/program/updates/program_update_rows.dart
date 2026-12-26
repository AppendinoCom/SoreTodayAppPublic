import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../domain/plan/update/own_exercises.dart';
import '../../../domain/plan/update/program_changes.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../l10n/plan_texts_delegate.dart';
import '../../common/effort_text.dart';
import '../plan_text.dart';
import 'plan_change_text.dart';

/// A part of the sheet: its title, what the ticks under it mean, and with
/// [onAll] a button that sets them all.
class UpdateSection extends StatelessWidget {
  const UpdateSection({
    required this.title,
    this.hint,
    this.isAllOn = true,
    this.onAll,
    super.key,
  });

  final String title;
  final String? hint;
  final bool isAllOn;

  /// `null` where there is nothing to choose.
  final ValueChanged<bool>? onAll;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppText.cardTitle.copyWith(color: c.tx)),
              if (hint case final hint?)
                Text(hint, style: AppText.bodySm.copyWith(color: c.mu)),
            ],
          ),
        ),
        if (onAll case final onAll?)
          TextButton(
            onPressed: () => onAll(!isAllOn),
            child: Text(isAllOn ? l10n.gymSelectNone : l10n.gymSelectAll),
          ),
      ],
    );
  }
}

/// One exercise with what changes about it, a line for each change.
class ExerciseChangesRow extends StatelessWidget {
  const ExerciseChangesRow(
    this.changes, {
    required this.weekCount,
    required this.scale,
    this.isOn = true,
    this.onChanged,
    super.key,
  });

  final List<PlanChange> changes;
  final int weekCount;
  final EffortScale scale;

  /// Whether the lifter takes the changes.
  final bool isOn;

  /// `null` where they come all or none.
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _TickRow(
      title: changes.first.exercise,
      lines: [
        for (final change in changes)
          planChangeText(l10n, change, weekCount: weekCount, scale: scale),
      ],
      isOn: isOn,
      onChanged: onChanged,
    );
  }
}

/// An exercise the new version does not have, with where it is trained.
class OwnExerciseRow extends StatelessWidget {
  const OwnExerciseRow(
    this.own, {
    required this.weekCount,
    required this.isOn,
    required this.onChanged,
    super.key,
  });

  final OwnExercise own;
  final int weekCount;

  /// Whether it stays in the plan.
  final bool isOn;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final weeks = own.weeks;
    return _TickRow(
      title: own.name,
      lines: [
        [
          l10n.plan(own.dayName),
          if (weekCount > 1)
            weeks.length == weekCount
                ? l10n.puEveryWeek
                : l10n.puWeeks(weeks.length, weekRanges(weeks)),
        ].join(' · '),
      ],
      isOn: isOn,
      onChanged: onChanged,
    );
  }
}

class _TickRow extends StatelessWidget {
  const _TickRow({
    required this.title,
    required this.lines,
    required this.isOn,
    required this.onChanged,
  });

  final String title;
  final List<String> lines;
  final bool isOn;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final color = isOn ? c.tx : c.mu;
    final text = Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppText.cardTitleSm.copyWith(color: color)),
          const SizedBox(height: 2),
          for (final line in lines)
            Text(line, style: AppText.bodySm.copyWith(color: color)),
        ],
      ),
    );
    final onChanged = this.onChanged;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.divider)),
      ),
      child: onChanged == null
          ? text
          : MergeSemantics(
              child: InkWell(
                onTap: () {
                  HapticFeedback.selectionClick();
                  onChanged(!isOn);
                },
                child: Row(
                  children: [
                    Expanded(child: text),
                    Checkbox(
                      value: isOn,
                      onChanged: (on) => onChanged(on ?? false),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
