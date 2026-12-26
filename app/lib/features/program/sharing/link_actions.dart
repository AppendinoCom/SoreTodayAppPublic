import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/sharing/shares_api.dart';
import '../../../data/sharing/sharing_providers.dart';
import '../../../data/routine_folder_providers.dart';
import '../../../data/routine_repository.dart';
import '../../../domain/account/account_capabilities.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../settings/account/account_controller.dart';
import '../../settings/account/account_sheets.dart';
import '../../settings/account/capabilities_provider.dart';
import 'link_controller.dart';
import 'link_sheet.dart';
import 'plan_share_actions.dart';

/// Shows the public link of the program [programId], making it when there
/// is none; on a device without an account it says so and offers the file.
Future<void> linkProgram(
  BuildContext context,
  WidgetRef ref,
  String programId,
  String name,
) => _link(
  context,
  ref,
  LinkRequest(ProgramSource(programId), name),
  shareFile: () => shareProgram(context, ref, programId),
);

/// Lets the lifter tick routines of [routines] and shows their link.
Future<void> linkRoutines(
  BuildContext context,
  WidgetRef ref,
  List<StoredRoutine> routines,
) async {
  final chosen = await chooseRoutines(context, ref, routines, forLink: true);
  if (chosen == null || chosen.isEmpty || !context.mounted) return;
  final names = [
    for (final entry in routines)
      if (chosen.contains(entry.routine.id)) entry.routine.name,
  ];
  final l10n = AppLocalizations.of(context);
  await _link(
    context,
    ref,
    LinkRequest(
      RoutinesSource(chosen),
      names.length == 1 ? names.single : l10n.shareRoutineCount(names.length),
    ),
    shareFile: () => shareRoutines(context, ref, chosen),
  );
}

/// Shows the public link of the routine folder [folderId] with every
/// routine in it, making it when there is none.
Future<void> linkFolder(
  BuildContext context,
  WidgetRef ref,
  String folderId,
  String name,
) => _link(
  context,
  ref,
  LinkRequest(FolderSource(folderId), name),
  shareFile: () async {
    final shelf = ref.read(routineShelfProvider).value;
    final ids = shelf?.routinesIn(folderId) ?? const <String>[];
    if (ids.isEmpty) return;
    await shareRoutines(context, ref, {...ids});
  },
);

/// Why this device cannot make a link now; `null` when it can.
String? linkRefusal(WidgetRef ref, AppLocalizations l10n) {
  final signedIn = ref.read(accountControllerProvider).user != null;
  if (!signedIn || ref.read(sharesApiProvider) == null) {
    return l10n.linkNeedsAccount;
  }
  final capabilities = ref.read(accountCapabilitiesProvider).value;
  if (capabilities?.withholds(Capability.publish) ?? false) {
    return l10n.linkNotAllowed;
  }
  return null;
}

Future<void> _link(
  BuildContext context,
  WidgetRef ref,
  LinkRequest request, {
  required Future<void> Function() shareFile,
}) async {
  final l10n = AppLocalizations.of(context);
  final refusal = linkRefusal(ref, l10n);
  if (refusal != null) {
    final share = await showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      useSafeArea: true,
      builder: (context) => AccountSheet(
        title: l10n.linkSheetTitle(request.name),
        body: refusal,
        children: [
          FilledButton.icon(
            key: const ValueKey('link_share_file'),
            onPressed: () => Navigator.of(context).pop(true),
            icon: const Icon(Icons.ios_share_rounded, size: 18),
            label: Text(l10n.linkShareFile),
          ),
          const SizedBox(height: 4),
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.settingsDataConfirmCancel),
          ),
        ],
      ),
    );
    if (share ?? false) await shareFile();
    return;
  }
  await showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => LinkSheet(request: request),
  );
}

/// Opens the sheet of a link from the list of the lifter's links.
Future<void> showLinkOf(BuildContext context, PublicLink link) {
  final LinkSource source = switch (link) {
    PublicLink(:final programId?) => ProgramSource(programId),
    PublicLink(:final folderId?) => FolderSource(folderId),
    _ => RoutinesSource({...link.routineIds}),
  };
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => LinkSheet(request: LinkRequest(source, link.name)),
  );
}
