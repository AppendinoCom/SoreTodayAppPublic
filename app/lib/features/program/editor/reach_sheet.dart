import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../domain/plan/edit/edit_reach.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'editor_parts.dart';

/// Asks which weeks an edit made in [week] is for. Gives back `null` when
/// the lifter leaves the sheet, so nothing is saved.
///
/// The choice offered first leaves the weeks behind the lifter alone while
/// they follow the program ([isRunning]); see `defaultReach`.
Future<EditReach?> showReachSheet(
  BuildContext context, {
  required int week,
  required int weekCount,
  required bool isRunning,
  required String confirmLabel,
}) => showEditorSheet<EditReach>(
  context,
  (context) => _ReachSheet(
    week: week,
    weekCount: weekCount,
    confirmLabel: confirmLabel,
    initial: defaultReach(
      week: week,
      weekCount: weekCount,
      isRunning: isRunning,
    ),
  ),
);

class _ReachSheet extends StatefulWidget {
  const _ReachSheet({
    required this.week,
    required this.weekCount,
    required this.confirmLabel,
    required this.initial,
  });

  final int week;
  final int weekCount;
  final String confirmLabel;
  final EditReach initial;

  @override
  State<_ReachSheet> createState() => _ReachSheetState();
}

class _ReachSheetState extends State<_ReachSheet> {
  late EditReach _reach = widget.initial;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final week = widget.week, count = widget.weekCount;
    (String, String) words(EditReach reach) => switch (reach) {
      EditReach.thisWeek => (
        l10n.editReachThisWeek(week),
        l10n.editReachThisWeekHint,
      ),
      EditReach.fromThisWeek => (
        l10n.editReachFromThisWeek(week),
        l10n.editReachFromThisWeekHint(week, count),
      ),
      EditReach.everyWeek => (
        l10n.editReachEveryWeek,
        l10n.editReachEveryWeekHint(count),
      ),
    };
    return SheetForm(
      title: l10n.editReachTitle,
      footer: FilledButton(
        onPressed: () => Navigator.of(context).pop(_reach),
        child: Text(widget.confirmLabel),
      ),
      children: [
        for (final reach in reachChoices(week: week, weekCount: count))
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _Choice(
              title: words(reach).$1,
              hint: words(reach).$2,
              isSelected: reach == _reach,
              onTap: () => setState(() => _reach = reach),
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
          child: Text(
            l10n.editReachCycleNote,
            style: AppText.caption.copyWith(color: c.mu),
          ),
        ),
      ],
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.title,
    required this.hint,
    required this.isSelected,
    required this.onTap,
  });

  final String title;
  final String hint;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Semantics(
      button: true,
      selected: isSelected,
      child: Material(
        color: isSelected ? c.acl : c.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.option),
          side: BorderSide(color: isSelected ? c.ac : c.bds),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Row(
              children: [
                Icon(
                  isSelected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: isSelected ? c.ac : c.li,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppText.cardTitleSm.copyWith(
                          color: c.tx,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(hint, style: AppText.caption.copyWith(color: c.mu)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
