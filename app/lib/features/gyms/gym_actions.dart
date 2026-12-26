import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../data/gym_providers.dart';
import '../../domain/gym/gym.dart';
import '../../l10n/generated/app_localizations.dart';

/// Saves a copy of [gym] named after it and gives it back.
Future<Gym> duplicateGym(BuildContext context, WidgetRef ref, Gym gym) {
  final l10n = AppLocalizations.of(context);
  return ref
      .read(gymsProvider.notifier)
      .duplicate(gym, name: l10n.gymCopyName(gym.name));
}

/// Deletes [gym] once the lifter says yes; `true` when it is gone.
Future<bool> deleteGym(BuildContext context, WidgetRef ref, Gym gym) async {
  final l10n = AppLocalizations.of(context);
  final c = context.c;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(
        l10n.gymDeleteTitle(gym.name),
        style: AppText.section.copyWith(color: c.tx),
      ),
      content: Text(
        l10n.gymDeleteBody,
        style: AppText.bodySm.copyWith(color: c.mu),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.actionCancel, style: TextStyle(color: c.mu)),
        ),
        TextButton(
          key: const Key('gym_delete_confirm'),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.actionDelete, style: TextStyle(color: c.rd)),
        ),
      ],
    ),
  );
  if (confirmed != true) return false;
  await ref.read(gymsProvider.notifier).delete(gym.id);
  return true;
}
