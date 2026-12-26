import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../l10n/generated/app_localizations.dart';

/// The way to add an exercise and, on a draft without any, what that means.
class DraftEditorFooter extends StatelessWidget {
  const DraftEditorFooter({
    required this.isEmpty,
    required this.emptyBody,
    required this.onAdd,
    super.key,
  });

  final bool isEmpty;
  final String emptyBody;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 28),
            child: Column(
              children: [
                Icon(Icons.fitness_center_rounded, size: 40, color: c.li),
                const SizedBox(height: 12),
                Text(
                  l10n.editDayEmptyTitle,
                  textAlign: TextAlign.center,
                  style: AppText.section.copyWith(color: c.tx),
                ),
                const SizedBox(height: 6),
                Text(
                  emptyBody,
                  textAlign: TextAlign.center,
                  style: AppText.bodySm.copyWith(color: c.mu),
                ),
              ],
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
            child: Text(
              l10n.editDayHint,
              style: AppText.caption.copyWith(color: context.c.mu),
            ),
          ),
        OutlinedButton.icon(
          onPressed: onAdd,
          icon: const Icon(Icons.add_rounded, size: 20),
          label: Text(l10n.editAddExercise),
        ),
      ],
    );
  }
}
