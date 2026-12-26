import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';

import '../../../data/providers.dart';
import '../../../data/routine_providers.dart';
import '../../../domain/templates/plan_templates.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../l10n/plan_texts_delegate.dart';
import '../editor/edit_session.dart';
import '../editor/editor_parts.dart';
import '../program_library_state.dart';

/// Stores a copy of a routine template as a routine of the lifter's own
/// and shows it among their routines.
Future<void> addRoutineTemplate(
  BuildContext context,
  WidgetRef ref,
  RoutineTemplate template,
) async {
  final l10n = AppLocalizations.of(context);
  final ids = ref.read(editIdsProvider);
  final routine = template.build(
    id: ids(),
    languageCode: l10n.localeName,
    newSlotId: ids,
  );
  await ref
      .read(routineRepositoryProvider)
      .save(routine, at: ref.read(clockProvider)());
  if (!context.mounted) return;
  showEditorMessage(
    context,
    l10n.rtRoutineAdded(l10n.routineName(routine.name)),
  );
  context.go(routinesRouteAt(routine.id));
}

/// Stores a copy of a program template as a program of the lifter's own.
/// A lifter without a program starts following it right away; one who has
/// a program finds it among their programs.
Future<void> addProgramTemplate(
  BuildContext context,
  WidgetRef ref,
  PlanTemplates templates,
  ProgramTemplate template,
) async {
  final l10n = AppLocalizations.of(context);
  final programs = ref.read(programRepositoryProvider);
  final program = templates.buildProgram(
    template,
    id: 'own.${ref.read(editIdsProvider)()}',
    languageCode: l10n.localeName,
  );
  final hasProgram = await programs.activeRun() != null;
  await programs.create(program);
  if (hasProgram) {
    // The library changed for every screen that lists it.
    ref.read(dataEpochProvider.notifier).bump();
  } else {
    await ref.read(libraryControllerProvider).switchTo(program.id);
  }
  if (!context.mounted) return;
  showEditorMessage(
    context,
    hasProgram
        ? l10n.programAdded(l10n.plan(program.name))
        : l10n.rtProgramStarted(l10n.plan(program.name)),
  );
  if (!hasProgram) context.go(programRoute);
}
