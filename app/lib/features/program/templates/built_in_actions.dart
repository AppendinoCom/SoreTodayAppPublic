import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';

import '../../../data/built_in_programs.dart';
import '../../../data/program_repository.dart';
import '../../../data/providers.dart';
import '../../../domain/builtin/built_in_program.dart';
import '../../../domain/catalogue/plan_offer.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../l10n/plan_texts_delegate.dart';
import '../editor/editor_parts.dart';
import '../program_library_state.dart';
import 'built_in_sheet.dart';
import '../../common/notice/notice.dart';

/// Shows a built-in program and does what the lifter chooses there: make
/// it their own, or, when they have it already, follow or open their copy.
/// Once it is the one to follow, the program page opens (the list it was
/// shown over is left).
Future<void> showBuiltInProgram(
  BuildContext context,
  WidgetRef ref,
  BuiltInOffer offer,
) async {
  final entry = offer.entry;
  final owned = (await ref.read(ownedBuiltInProvider.future))[entry.id];
  final follows = await ref.read(programRepositoryProvider).activeRun() != null;
  if (!context.mounted) return;
  final choice = await showEditorSheet<BuiltInChoice>(
    context,
    (context) => BuiltInProgramSheet(
      offer: offer,
      ownedIsActive: owned?.isActive,
      followsProgram: follows,
    ),
  );
  if (choice == null || !context.mounted) return;
  final started = switch (choice) {
    BuiltInChoice.add => await _add(context, ref, entry),
    BuiltInChoice.useOwned => await _use(ref, owned!),
    BuiltInChoice.openOwned => true,
  };
  if (!started || !context.mounted) return;
  context.go(programRoute);
}

/// Stores the program as the lifter's own; `true` when it is now the one
/// they follow.
Future<bool> _add(
  BuildContext context,
  WidgetRef ref,
  BuiltInProgram entry,
) async {
  final l10n = AppLocalizations.of(context);
  final program = await ref.read(builtInProgramProvider(entry.asset).future);
  final added = await ref
      .read(builtInProgramServiceProvider)
      .add(program, ids: entry.ids, at: ref.read(clockProvider)());
  ref.read(dataEpochProvider.notifier).bump();
  if (!context.mounted) return false;
  final message = switch (added) {
    BuiltInAdded.started => l10n.rtProgramStarted(l10n.plan(program.name)),
    BuiltInAdded.added => l10n.programAdded(l10n.plan(program.name)),
    BuiltInAdded.alreadyOwned => l10n.bpOwnedNote,
  };
  showEditorMessage(
    context,
    message,
    kind: added == BuiltInAdded.alreadyOwned
        ? NoticeKind.info
        : NoticeKind.success,
  );
  return added == BuiltInAdded.started;
}

Future<bool> _use(WidgetRef ref, StoredProgram owned) async {
  await ref.read(libraryControllerProvider).switchTo(owned.program.id);
  return true;
}
