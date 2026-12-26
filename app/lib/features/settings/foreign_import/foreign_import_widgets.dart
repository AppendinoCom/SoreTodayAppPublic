import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../domain/import/foreign_exercises.dart';
import '../../../l10n/generated/app_localizations.dart';

/// A label and its value in one line of a card. The value keeps to the
/// right edge and may take up to a little over half the line.
class StatRow extends StatelessWidget {
  const StatRow({
    required this.label,
    required this.value,
    this.isCount = true,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
    super.key,
  });

  final String label;
  final String value;

  /// A number, set in the app's counter type; otherwise body text.
  final bool isCount;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final style = isCount ? AppText.counter : AppText.bodySm;
    return Padding(
      padding: padding,
      child: LayoutBuilder(
        builder: (context, constraints) => Row(
          children: [
            Expanded(
              child: Text(label, style: AppText.bodyLg.copyWith(color: c.tx)),
            ),
            const SizedBox(width: 12),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: constraints.maxWidth * 0.55,
              ),
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: style.copyWith(color: c.tx),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A remark in amber, for what does not come in as it was.
class NoteBox extends StatelessWidget {
  const NoteBox({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      margin: const EdgeInsets.only(bottom: 22),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.aml,
        borderRadius: BorderRadius.circular(AppRadii.option),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, size: 18, color: c.am),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: AppText.secondary.copyWith(color: c.tx)),
          ),
        ],
      ),
    );
  }
}

/// A name of the file nothing was found for: how many sets it has, what
/// it becomes, and the way to point it at an exercise.
class UnmatchedTile extends StatelessWidget {
  const UnmatchedTile({
    required this.name,
    required this.onPick,
    required this.onUnpick,
    this.pickedName,
    super.key,
  });

  final ResolvedName name;

  /// The exercise the lifter picked for it, if they did.
  final String? pickedName;
  final VoidCallback? onPick;
  final VoidCallback? onUnpick;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final picked = pickedName;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 6, 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.cardTitleSm.copyWith(color: c.tx),
                ),
                const SizedBox(height: 2),
                Text(
                  [
                    l10n.setCount(name.setCount),
                    if (picked == null)
                      l10n.extBecomesOwn
                    else
                      l10n.extPickedAs(picked),
                  ].join(' · '),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.caption.copyWith(
                    color: picked == null ? c.mu : c.acd,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (picked == null)
            TextButton(onPressed: onPick, child: Text(l10n.extPick))
          else
            IconButton(
              tooltip: l10n.extUnpick,
              onPressed: onUnpick,
              icon: Icon(Icons.close_rounded, color: c.mu),
            ),
        ],
      ),
    );
  }
}
