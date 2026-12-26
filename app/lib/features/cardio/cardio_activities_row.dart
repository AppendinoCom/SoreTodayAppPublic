import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/cardio/cardio_modality.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/option_sheet.dart';
import 'cardio_labels.dart';

/// The activities that can be suggested: every one but "another activity".
final List<CardioModality> suggestable = [
  for (final m in CardioModality.values)
    if (m.isSuggested) m,
];

/// What the row says the lifter does: all, all but one, or how many.
/// [standalone] spells "activities" out for a line read on its own, as
/// the Profile tab's Cardio row.
String activitiesDoneText(
  AppLocalizations l10n,
  Set<CardioModality> skipped, {
  bool standalone = false,
}) {
  final left = [
    for (final m in suggestable)
      if (skipped.contains(m)) m,
  ];
  return switch (left) {
    [] => standalone ? l10n.cardioSettingsRowAll : l10n.cardioActivitiesAll,
    [final one] => l10n.cardioActivitiesAllBut(modalityLabel(l10n, one)),
    _ =>
      (standalone ? l10n.cardioSettingsRowCount : l10n.cardioActivitiesCount)(
        suggestable.length - left.length,
        suggestable.length,
      ),
  };
}

/// "Activities I do": the current choice, and a sheet to tick what the
/// lifter does. What is left unticked is never suggested or planned.
class CardioActivitiesRow extends StatelessWidget {
  const CardioActivitiesRow({
    required this.skipped,
    required this.onChanged,
    super.key,
  });

  final Set<CardioModality> skipped;
  final ValueChanged<Set<CardioModality>> onChanged;

  Future<void> _open(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final picked = await showOptionSheet<CardioModality>(
      context,
      title: l10n.cardioActivitiesIDo,
      multiple: true,
      selected: {
        for (final m in suggestable)
          if (!skipped.contains(m)) m,
      },
      groups: [
        SheetOptionGroup([
          for (final m in suggestable)
            SheetOption(
              m,
              modalityLabel(l10n, m),
              leading: Icon(modalityIcon(m)),
            ),
        ]),
      ],
    );
    // Leaving the sheet, or ticking nothing at all, changes nothing.
    if (picked == null || picked.isEmpty) return;
    onChanged(suggestable.toSet().difference(picked));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final radius = BorderRadius.circular(AppRadii.field);
    return Material(
      color: c.seg,
      borderRadius: radius,
      child: InkWell(
        key: const Key('cardio_activities_i_do'),
        borderRadius: radius,
        onTap: () => _open(context),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  activitiesDoneText(l10n, skipped),
                  style: AppText.bodySm.copyWith(
                    color: c.tx,
                    fontWeight: FontWeight.w600,
                  ),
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
