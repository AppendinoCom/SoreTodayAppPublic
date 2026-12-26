import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../data/routine_providers.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../coaching/coaching.dart';
import '../../common/choices/action_sheet.dart';
import 'link_actions.dart';
import 'paste_link_sheet.dart';
import 'plan_share_actions.dart';

enum _PlansAction {
  linkProgram,
  linkRoutines,
  shareProgram,
  shareRoutines,
  importPlan,
  openLink,
  myLinks,
}

/// The Plans tab's menu for sharing plans: a public link (with its QR code)
/// or a file of the program followed or of routines, opening a link or a
/// file someone sent, and the lifter's links.
class PlansMenu extends ConsumerWidget {
  const PlansMenu({this.programId, this.programName, super.key});

  /// The program the lifter follows, if any.
  final String? programId;
  final String? programName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final routines = ref.watch(routinesProvider).value ?? const [];
    final program = programId;
    // A coach who manages the plan brings in the plans; sharing stays.
    final managed = watchPlanManager(ref) != null;
    return ActionSheetButton<_PlansAction>(
      key: const ValueKey('plans_menu'),
      tooltip: l10n.shareMenu,
      color: c.tx,
      onSelected: (action) => switch (action) {
        _PlansAction.linkProgram => linkProgram(
          context,
          ref,
          program!,
          programName ?? l10n.myLinksProgram,
        ),
        _PlansAction.linkRoutines => linkRoutines(context, ref, routines),
        _PlansAction.openLink => showPasteLink(context),
        _PlansAction.myLinks => context.push(myLinksRoute),
        _PlansAction.shareProgram => shareProgram(context, ref, program!),
        _PlansAction.shareRoutines => chooseRoutinesToShare(
          context,
          ref,
          routines,
        ),
        _PlansAction.importPlan => importPlanFile(context, ref),
      },
      actions: () => [
        if (program != null)
          SheetAction(
            value: _PlansAction.linkProgram,
            icon: Icons.qr_code_2_rounded,
            label: l10n.shareLinkProgram,
          ),
        if (routines.isNotEmpty)
          SheetAction(
            value: _PlansAction.linkRoutines,
            icon: Icons.qr_code_2_rounded,
            label: l10n.shareLinkRoutines,
          ),
        if (program != null)
          SheetAction(
            value: _PlansAction.shareProgram,
            icon: Icons.ios_share_rounded,
            label: l10n.shareProgram,
          ),
        if (routines.isNotEmpty)
          SheetAction(
            value: _PlansAction.shareRoutines,
            icon: Icons.ios_share_rounded,
            label: l10n.shareRoutines,
          ),
        if (!managed)
          SheetAction(
            value: _PlansAction.openLink,
            icon: Icons.link_rounded,
            label: l10n.sharePasteLink,
          ),
        if (!managed)
          SheetAction(
            value: _PlansAction.importPlan,
            icon: Icons.file_open_outlined,
            label: l10n.shareImport,
          ),
        SheetAction(
          value: _PlansAction.myLinks,
          icon: Icons.public_rounded,
          label: l10n.shareMyLinks,
        ),
      ],
    );
  }
}
