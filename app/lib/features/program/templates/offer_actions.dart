import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../data/built_in_routines.dart';
import '../../../data/plan_offer_providers.dart';
import '../../../data/providers.dart';
import '../../../data/template_providers.dart';
import '../../../domain/catalogue/plan_offer.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../editor/editor_parts.dart';
import 'built_in_actions.dart';
import 'folder_sheet.dart';
import 'template_actions.dart';
import 'template_sheet.dart';

/// Shows what is in a ready-made plan and does what the lifter chooses
/// there: a program of the catalogue is started or opened, everything else
/// is added as a copy of their own.
Future<void> openPlanOffer(
  BuildContext context,
  WidgetRef ref,
  PlanOffer offer,
) => switch (offer) {
  BuiltInOffer(:final entry) when !entry.isRoutineFolder => showBuiltInProgram(
    context,
    ref,
    offer,
  ),
  BuiltInOffer() => _showFolder(context, ref, offer),
  ProgramTemplateOffer() => _showProgramTemplate(context, ref, offer),
  RoutineTemplateOffer() => _showRoutineTemplate(context, ref, offer),
};

Future<bool> _isOwned(WidgetRef ref, PlanOffer offer) async =>
    (await ref.read(ownedOffersProvider.future)).contains(offer.id);

/// Adds the folder or the one routine the lifter picks and shows it where
/// it is, among their routines.
Future<void> _showFolder(
  BuildContext context,
  WidgetRef ref,
  BuiltInOffer offer,
) async {
  final l10n = AppLocalizations.of(context);
  final isOwned = await _isOwned(ref, offer);
  if (!context.mounted) return;
  final choice = await showEditorSheet<FolderChoice>(
    context,
    (context) => FolderSheet(offer: offer, isOwned: isOwned),
  );
  if (choice == null || !context.mounted) return;
  final service = ref.read(builtInRoutineServiceProvider);
  final at = ref.read(clockProvider)();
  final source = choice.source;
  final (id, name) = switch (choice) {
    WholeFolder() => (await service.addFolder(source, at: at), source.name),
    OneRoutine(:final dayId) => (
      await service.addRoutine(source, dayId, at: at),
      source.days.firstWhere((day) => day.id == dayId).name,
    ),
  };
  // The exercises it brought are new to every screen that names them.
  ref.read(dataEpochProvider.notifier).bump();
  if (!context.mounted) return;
  showEditorMessage(context, l10n.rtRoutineAdded(name));
  context.go(routinesRouteAt(id));
}

Future<void> _showProgramTemplate(
  BuildContext context,
  WidgetRef ref,
  ProgramTemplateOffer offer,
) async {
  final l10n = AppLocalizations.of(context);
  final templates = await ref.read(planTemplatesProvider.future);
  final isOwned = await _isOwned(ref, offer);
  if (!context.mounted) return;
  final add = await showEditorSheet<bool>(
    context,
    (context) => TemplateSheet(
      offer: offer,
      days: templates.daysOf(offer.template, offer.languageCode),
      isOwned: isOwned,
      addLabel: l10n.rtAddToPrograms,
    ),
  );
  if ((add ?? false) && context.mounted) {
    await addProgramTemplate(context, ref, templates, offer.template);
  }
}

Future<void> _showRoutineTemplate(
  BuildContext context,
  WidgetRef ref,
  RoutineTemplateOffer offer,
) async {
  final l10n = AppLocalizations.of(context);
  final isOwned = await _isOwned(ref, offer);
  if (!context.mounted) return;
  final add = await showEditorSheet<bool>(
    context,
    (context) => TemplateSheet(
      offer: offer,
      days: [offer.template.preview(offer.languageCode)],
      isOwned: isOwned,
      addLabel: l10n.rtAddToRoutines,
    ),
  );
  if ((add ?? false) && context.mounted) {
    await addRoutineTemplate(context, ref, offer.template);
  }
}
