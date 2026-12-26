import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../domain/progression/progression_rule.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/rule_names.dart';
import 'editor_parts.dart';

/// What the lifter picked in the rule sheet: a [rule], or (for one
/// exercise) `null` to follow the rule of its routine or day.
typedef RuleChoice = ({ProgressionRule? rule});

/// The progression rule as a row of the editor: what it is and, in one
/// line, what it does. A tap opens the choice.
class ProgressionTile extends StatelessWidget {
  const ProgressionTile({
    required this.title,
    required this.help,
    required this.onTap,
    this.label,
    this.icon = Icons.trending_up_rounded,
    super.key,
  });

  /// The rule's name, or "Like the routine: …".
  final String title;
  final String help;
  final VoidCallback onTap;

  /// The small label above it; "Progression" when left out.
  final String? label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final radius = BorderRadius.circular(AppRadii.cardSm);
    return Material(
      color: c.card,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: c.bd),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
          child: Row(
            children: [
              Icon(icon, color: c.ac, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label ?? l10n.ruleLabel,
                      style: AppText.caption.copyWith(
                        color: c.mu,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.cardTitleSm.copyWith(color: c.tx),
                    ),
                    Text(
                      help,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.caption.copyWith(color: c.mu),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: c.li),
            ],
          ),
        ),
      ),
    );
  }
}

/// The rule of a whole routine (or program day) as a row of the editor.
class RoutineRuleTile extends StatelessWidget {
  const RoutineRuleTile({
    required this.rule,
    required this.onChanged,
    super.key,
  });

  final ProgressionRule rule;
  final ValueChanged<ProgressionRule> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ProgressionTile(
      title: ruleName(l10n, rule),
      help: ruleHelp(l10n, rule),
      onTap: () async {
        final choice = await showRuleSheet(
          context,
          choices: ProgressionRule.forRoutine,
          selected: rule,
          subtitle: l10n.ruleRoutineHint,
        );
        if (choice != null) onChanged(choice.rule ?? ProgressionRule.none);
      },
    );
  }
}

/// Lets the lifter pick one of [choices]. With [inheritTitle] the first
/// option follows the routine's rule (`rule: null`). `null` when the sheet
/// is left without a choice.
Future<RuleChoice?> showRuleSheet(
  BuildContext context, {
  required List<ProgressionRule> choices,
  required ProgressionRule? selected,
  String? subtitle,
  String? inheritTitle,
}) => showEditorSheet<RuleChoice>(context, (context) {
  final l10n = AppLocalizations.of(context);
  void pick(ProgressionRule? rule) => Navigator.of(context).pop((rule: rule));
  return SheetForm(
    title: l10n.ruleSheetTitle,
    subtitle: subtitle,
    children: [
      if (inheritTitle != null)
        _RuleOption(
          title: inheritTitle,
          help: l10n.ruleInheritHelp,
          isSelected: selected == null,
          onTap: () => pick(null),
        ),
      for (final rule in choices)
        _RuleOption(
          title: ruleName(l10n, rule),
          help: ruleHelp(l10n, rule),
          isSelected: selected == rule,
          onTap: () => pick(rule),
        ),
    ],
  );
});

class _RuleOption extends StatelessWidget {
  const _RuleOption({
    required this.title,
    required this.help,
    required this.isSelected,
    required this.onTap,
  });

  final String title;
  final String help;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: isSelected ? c.acl : c.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.cardSm),
          side: BorderSide(color: isSelected ? c.ac : c.bd),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Semantics(
            selected: isSelected,
            button: true,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 14, 10),
              child: Row(
                children: [
                  Icon(
                    isSelected
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded,
                    color: isSelected ? c.ac : c.li,
                    size: 22,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: AppText.cardTitleSm.copyWith(
                            color: isSelected ? c.acd : c.tx,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          help,
                          style: AppText.caption.copyWith(color: c.mu),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
