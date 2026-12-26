import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../data/providers.dart';
import '../../../domain/catalogue/plan_offer.dart';
import '../../../domain/model/routine.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../l10n/plan_texts_delegate.dart';
import '../../common/choices/value_row.dart' show isLargeText;
import '../editor/editor_parts.dart';
import '../routines/routine_sheet.dart';
import 'day_preview.dart';
import 'offer_text.dart';

/// What a starter program or routine holds, day by day, with the button
/// that adds it. Pops with `true` when the lifter wants it.
class TemplateSheet extends ConsumerWidget {
  const TemplateSheet({
    required this.offer,
    required this.days,
    required this.isOwned,
    required this.addLabel,
    super.key,
  });

  final PlanOffer offer;
  final List<Routine> days;

  /// Whether the lifter has a copy of it: adding makes another one.
  final bool isOwned;
  final String addLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final exercises = ref.watch(exerciseCatalogueProvider).value ?? const {};
    final note = isOwned ? l10n.ppPlanOwned : null;
    return SheetForm(
      title: l10n.plan(offer.name),
      subtitle: offer.summary.isEmpty ? null : l10n.plan(offer.summary),
      footer: AddCopyFooter(
        note: note,
        label: isOwned ? l10n.ppAddCopy : addLabel,
        onAdd: () => Navigator.of(context).pop(true),
      ),
      children: [
        OfferFactsLine(offer),
        CopyNote(note),
        if (days.length == 1)
          SlotList(routine: days.single, exercises: exercises)
        else
          for (final day in days) DayPreview(day: day, exercises: exercises),
      ],
    );
  }
}

/// What a plan is chosen by, under the title of its sheet.
class OfferFactsLine extends StatelessWidget {
  const OfferFactsLine(this.offer, {super.key});

  final PlanOffer offer;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      offerFacts(AppLocalizations.of(context), offer),
      style: AppText.secondary.copyWith(color: context.c.tx),
    ),
  );
}

/// The button that adds a plan as the lifter's own. Where they have it
/// already, [note] says over the button that this makes a copy, so it
/// shows however far the sheet is scrolled. Large text would leave no room
/// for the plan itself; there the note is a [CopyNote] in the sheet.
class AddCopyFooter extends StatelessWidget {
  const AddCopyFooter({
    required this.label,
    required this.onAdd,
    this.note,
    super.key,
  });

  final String label;
  final VoidCallback onAdd;
  final String? note;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (note case final note? when !isLargeText(context)) ...[
        // Apart from the exercises that scroll beneath it.
        Divider(height: 1, color: context.c.divider),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: _noteText(context, note),
        ),
      ],
      FilledButton(onPressed: onAdd, child: Text(label)),
    ],
  );
}

/// The note of an [AddCopyFooter] at large text, before what the plan has.
class CopyNote extends StatelessWidget {
  const CopyNote(this.note, {super.key});

  final String? note;

  @override
  Widget build(BuildContext context) => switch (note) {
    final note? when isLargeText(context) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: _noteText(context, note),
    ),
    _ => const SizedBox.shrink(),
  };
}

Widget _noteText(BuildContext context, String note) =>
    Text(note, style: AppText.bodySm.copyWith(color: context.c.mu));
