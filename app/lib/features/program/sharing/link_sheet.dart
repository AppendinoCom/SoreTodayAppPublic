import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../app/theme.dart';
import '../../../data/sharing/shares_api.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/notice/notice.dart';
import '../../common/qr_card.dart';
import '../../settings/settings_widgets.dart';
import 'link_controller.dart';

/// The public link of a plan: its QR code, the address to copy or send,
/// whether the library lists it, a fresh snapshot, and revoking it.
class LinkSheet extends ConsumerWidget {
  const LinkSheet({required this.request, super.key});

  final LinkRequest request;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final state = ref.watch(linkControllerProvider(request));
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          key: const ValueKey('link_sheet'),
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.linkSheetTitle(request.name),
              style: AppText.section.copyWith(color: c.tx),
            ),
            const SizedBox(height: 16),
            ...switch (state) {
              LinkLoading() => [_Waiting(text: l10n.linkMaking)],
              LinkFailed(:final notOnServer) => [
                Text(
                  notOnServer ? l10n.linkNotOnServer : l10n.linkFailed,
                  style: AppText.bodySm.copyWith(color: c.rd),
                ),
              ],
              LinkReady(:final link) => _ready(context, ref, link),
            },
          ],
        ),
      ),
    );
  }

  List<Widget> _ready(BuildContext context, WidgetRef ref, PublicLink link) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final controller = ref.read(linkControllerProvider(request).notifier);
    final notices = Notices.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final taken = DateFormat.yMMMd(locale)
        .add_Hm()
        .format(link.updatedAt.toLocal());
    return [
      QrCard(
        key: const ValueKey('link_qr'),
        data: link.url,
        label: l10n.linkQrLabel,
      ),
      const SizedBox(height: 14),
      SelectableText(
        link.url,
        key: const ValueKey('link_url'),
        textAlign: TextAlign.center,
        style: AppText.secondary.copyWith(color: c.tx),
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              key: const ValueKey('link_copy'),
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: link.url));
                notices.show(l10n.linkCopied);
              },
              icon: const Icon(Icons.copy_rounded, size: 18),
              label: Text(l10n.linkCopy),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: FilledButton.icon(
              key: const ValueKey('link_share'),
              onPressed: () => _shareUrl(context, link),
              icon: const Icon(Icons.ios_share_rounded, size: 18),
              label: Text(l10n.linkShare),
            ),
          ),
        ],
      ),
      const SizedBox(height: 14),
      SettingsGroup(
        label: l10n.linkWhoSees,
        children: [
          SwitchTile(
            key: const ValueKey('link_listed'),
            icon: Icons.public_rounded,
            title: l10n.linkListed,
            subtitle: link.listed ? l10n.linkListedOn : l10n.linkListedOff,
            value: link.listed,
            onChanged: controller.setListed,
          ),
          SettingsTile(
            icon: Icons.update_rounded,
            title: l10n.linkSnapshot(taken),
            trailing: TextButton(
              key: const ValueKey('link_refresh'),
              onPressed: () async {
                if (await controller.refresh()) {
                  notices.show(l10n.linkRefreshed);
                }
              },
              child: Text(l10n.linkRefresh),
            ),
          ),
        ],
      ),
      TextButton(
        key: const ValueKey('link_revoke'),
        onPressed: () => revokeLink(context, ref, link, request: request),
        style: TextButton.styleFrom(foregroundColor: c.rd),
        child: Text(l10n.linkRevoke),
      ),
    ];
  }

  Future<void> _shareUrl(BuildContext context, PublicLink link) async {
    final box = context.findRenderObject() as RenderBox?;
    await SharePlus.instance.share(
      ShareParams(
        uri: Uri.parse(link.url),
        sharePositionOrigin: box == null || !box.hasSize
            ? null
            : box.localToGlobal(Offset.zero) & box.size,
      ),
    );
  }
}

class _Waiting extends StatelessWidget {
  const _Waiting({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          SizedBox.square(
            dimension: 22,
            child: CircularProgressIndicator(strokeWidth: 2, color: c.ac),
          ),
          const SizedBox(height: 12),
          Text(text, style: AppText.secondary.copyWith(color: c.mu)),
        ],
      ),
    );
  }
}
