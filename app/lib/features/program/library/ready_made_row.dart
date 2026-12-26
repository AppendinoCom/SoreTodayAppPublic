import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'library_parts.dart';

/// The way to the plans that come with the app, as a row of a
/// [LibraryList].
class ReadyMadeRow extends StatelessWidget {
  const ReadyMadeRow({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return LibraryRow(
      key: const ValueKey('wk_ready_made'),
      icon: Icons.menu_book_rounded,
      color: c.acd,
      tint: c.acl,
      title: l10n.wkReadyMade,
      subtitle: l10n.wkReadyMadeSub,
      onTap: () => context.push(templatesRoute),
    );
  }
}
