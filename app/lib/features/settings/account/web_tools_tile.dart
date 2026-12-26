import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/account/server_connection.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/exercise_video.dart' show openLinkProvider;
import '../../common/notice/notice.dart';
import '../settings_widgets.dart';
import 'server_document.dart';

/// *MCP and API*: opens the page of the server's web that connects an
/// assistant and leads to API keys. The same on every server; the app
/// itself makes no keys, and what the account may use the web says.
class WebToolsTile extends ConsumerWidget {
  const WebToolsTile({super.key});

  /// The page of the web, under the server's `urls.web`.
  static const _page = '/connect';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    // Read ahead, so a tap opens the page without a wait.
    ref.watch(serverDocumentProvider);
    return SettingsTile(
      key: const ValueKey('account_web_tools'),
      icon: Icons.hub_outlined,
      title: l10n.webToolsTitle,
      subtitle: l10n.webToolsSubtitle,
      onTap: () => _open(context, ref),
    );
  }

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    final failed = AppLocalizations.of(context).webToolsFailed;
    final notices = Notices.of(context);
    final open = ref.read(openLinkProvider);
    try {
      final web =
          ref.read(serverConnectionProvider).server?.webUrl ??
          ref.read(serverDocumentProvider).value?.webUrl ??
          // It did not answer when the page opened: once more now.
          (await ref.refresh(serverDocumentProvider.future))?.webUrl;
      if (web != null && await open(_pageOf(web))) return;
    } on Object {
      // No browser took it: said below, as any other failure.
    }
    notices.error(failed);
  }

  static Uri _pageOf(Uri web) =>
      web.replace(path: '${web.path.replaceAll(RegExp(r'/+$'), '')}$_page');
}
