import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../data/cardio_providers.dart';
import '../../domain/cardio/cardio_modality.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/option_sheet.dart';
import 'cardio_labels.dart';

/// What the suggestion is done on, as a value row: `Train on  Suggested ›`.
/// A tap lists what the active gym has, plus outdoors; Suggested lets the
/// suggestion choose.
class CardioPickRow extends ConsumerWidget {
  const CardioPickRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final pick = ref.watch(cardioPickProvider);
    return InkWell(
      key: const Key('cardio_pick'),
      borderRadius: BorderRadius.circular(AppRadii.cardSm),
      onTap: () => _choose(context, ref),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Expanded(
              child: Text(
                l10n.cardioTrainOn,
                style: AppText.secondary.copyWith(color: c.mu),
              ),
            ),
            Text(
              pick == null ? l10n.cardioSuggested : modalityLabel(l10n, pick),
              style: AppText.secondary.copyWith(
                color: c.tx,
                fontWeight: FontWeight.w600,
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: c.li, size: 20),
          ],
        ),
      ),
    );
  }

  Future<void> _choose(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final available = ref.read(gymCardioProvider);
    final skipped = ref.read(cardioPrefsProvider).value?.skipped ?? const {};
    final pick = ref.read(cardioPickProvider);
    SheetOption<CardioModality> option(CardioModality m) =>
        SheetOption(m, modalityLabel(l10n, m), leading: Icon(modalityIcon(m)));
    final picked = await showOptionSheet<CardioModality>(
      context,
      title: l10n.cardioTrainOn,
      noneLabel: l10n.cardioSuggested,
      selected: {?pick},
      groups: [
        SheetOptionGroup([
          for (final m in CardioModality.values)
            if (available.contains(m) && !skipped.contains(m)) option(m),
        ]),
        // Still there to pick by hand, after the rest.
        SheetOptionGroup(title: l10n.cardioGroupSkipped, [
          for (final m in CardioModality.values)
            if (available.contains(m) && skipped.contains(m)) option(m),
        ]),
      ],
    );
    if (picked == null) return;
    ref.read(cardioPickProvider.notifier).pick(picked.firstOrNull);
  }
}
