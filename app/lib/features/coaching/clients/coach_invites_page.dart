import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../app/theme.dart';
import '../../../data/coaching/coach_clients_providers.dart';
import '../../../data/coaching/coach_more_providers.dart';
import '../../../data/providers.dart';
import '../../../domain/coaching/coach_people.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/glass/glass.dart';
import '../../common/notice/notice.dart';
import '../../common/qr_card.dart';
import '../../program/editor/editor_parts.dart';
import '../../program/run_widgets.dart';
import 'coach_change.dart';
import 'coach_clients_page.dart';

/// Bringing clients in: an invite link with its QR code to show or send,
/// the open links to revoke, and a request by member id.
class CoachInvitesPage extends ConsumerStatefulWidget {
  const CoachInvitesPage({super.key});

  @override
  ConsumerState<CoachInvitesPage> createState() => _CoachInvitesPageState();
}

class _CoachInvitesPageState extends ConsumerState<CoachInvitesPage> {
  String _memberId = '';
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final loaded = ref.watch(coachInvitesProvider);
    final shown = shownWhileLoading(
      loaded,
      ref.read(coachCacheProvider).get<List<CoachInvite>>('invites'),
    );
    final now = ref.watch(clockProvider)();
    final open = [
      for (final invite in shown?.value ?? const <CoachInvite>[])
        if (invite.openAt(now)) invite,
    ];
    final editable = !(shown?.readOnly ?? true);
    return PageScaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(title: Text(l10n.coachInvite)),
      body: Builder(
        builder: (context) => ListView(
          key: const ValueKey('coach_invites_page'),
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24).underBars(context),
          children: [
            if (shown?.offline ?? false) ...[
              OfflineNote(empty: shown?.value == null),
              const SizedBox(height: 16),
            ],
            if (shown?.refreshing ?? false) const RefreshingLine(),
            Eyebrow(l10n.coachInviteLink),
            const SizedBox(height: 4),
            Text(
              l10n.coachInviteLinkHint,
              style: AppText.caption.copyWith(color: c.mu),
            ),
            const SizedBox(height: 10),
            FilledButton.icon(
              key: const ValueKey('coach_invite_make'),
              onPressed: editable && !_busy ? _make : null,
              icon: const Icon(Icons.qr_code_2_rounded, size: 18),
              label: Text(l10n.coachInviteMake),
            ),
            const SizedBox(height: 16),
            if (loaded is AsyncError && shown == null)
              LoadFailed(onRetry: () => ref.invalidate(coachInvitesProvider))
            else if (open.isNotEmpty) ...[
              Text(
                l10n.coachInvitesOpen,
                style: AppText.cardTitleSm.copyWith(color: c.tx),
              ),
              const SizedBox(height: 8),
              for (final invite in open) ...[
                _InviteRow(
                  invite: invite,
                  onRevoke: editable ? () => _revoke(invite) : null,
                ),
                const SizedBox(height: 8),
              ],
            ],
            const SizedBox(height: 20),
            Eyebrow(l10n.coachInviteMember),
            const SizedBox(height: 4),
            Text(
              l10n.coachInviteMemberHint,
              style: AppText.caption.copyWith(color: c.mu),
            ),
            const SizedBox(height: 10),
            DraftField(
              key: const ValueKey('coach_member_id'),
              value: _memberId,
              hint: 'ABCD-EFGH',
              capitalization: TextCapitalization.characters,
              onChanged: (text) => setState(() => _memberId = text),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              key: const ValueKey('coach_member_send'),
              onPressed: editable && !_busy && _memberId.trim().isNotEmpty
                  ? _request
                  : null,
              icon: const Icon(Icons.send_outlined, size: 18),
              label: Text(l10n.coachInviteSend),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _make() async {
    final api = ref.read(coachPeopleApiProvider);
    if (api == null) return;
    setState(() => _busy = true);
    CoachInvite? made;
    await runCoachChange(context, () async => made = await api.createInvite());
    if (!mounted) return;
    setState(() => _busy = false);
    ref.invalidate(coachInvitesProvider);
    final invite = made;
    if (invite?.url != null) await showInviteSheet(context, invite!);
  }

  Future<void> _revoke(CoachInvite invite) async {
    final l10n = AppLocalizations.of(context);
    final api = ref.read(coachPeopleApiProvider);
    if (api == null) return;
    if (await runCoachChange(
      context,
      () => api.revokeInvite(invite.id),
      done: l10n.coachInviteRevoked,
    )) {
      ref.invalidate(coachInvitesProvider);
    }
  }

  Future<void> _request() async {
    final l10n = AppLocalizations.of(context);
    final api = ref.read(coachPeopleApiProvider);
    if (api == null) return;
    setState(() => _busy = true);
    final sent = await runCoachChange(
      context,
      () => api.request(_memberId.trim()),
      done: l10n.coachInviteSent,
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (sent) _memberId = '';
    });
    if (sent) ref.invalidate(coachInboxProvider);
  }
}

class _InviteRow extends StatelessWidget {
  const _InviteRow({required this.invite, required this.onRevoke});

  final CoachInvite invite;
  final VoidCallback? onRevoke;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final day = DateFormat.yMMMd(l10n.localeName);
    return SurfaceCard(
      key: ValueKey('coach_invite_${invite.id}'),
      child: Row(
        children: [
          Icon(Icons.link_rounded, color: c.mu),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              l10n.coachInviteDates(
                day.format(invite.createdAt.toLocal()),
                day.format(invite.expiresAt.toLocal()),
              ),
              style: AppText.bodySm.copyWith(color: c.tx),
            ),
          ),
          if (onRevoke != null)
            TextButton(
              key: ValueKey('coach_invite_revoke_${invite.id}'),
              style: TextButton.styleFrom(foregroundColor: c.rd),
              onPressed: onRevoke,
              child: Text(l10n.coachInviteRevoke),
            ),
        ],
      ),
    );
  }
}

/// The new invite link: its QR code to scan from this screen, the address
/// to copy, and sending it on.
Future<void> showInviteSheet(BuildContext context, CoachInvite invite) =>
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheet) {
        final l10n = AppLocalizations.of(sheet);
        final notices = Notices.of(context);
        final url = invite.url!;
        final ends = DateFormat.yMMMd(l10n.localeName)
            .format(invite.expiresAt.toLocal());
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              key: const ValueKey('coach_invite_sheet'),
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.coachInviteSheetTitle,
                  style: AppText.section.copyWith(color: sheet.c.tx),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.coachInviteSheetBody(ends),
                  style: AppText.caption.copyWith(color: sheet.c.mu),
                ),
                const SizedBox(height: 16),
                QrCard(
                  key: const ValueKey('coach_invite_qr'),
                  data: url,
                  label: l10n.coachInviteQr,
                ),
                const SizedBox(height: 14),
                SelectableText(
                  url,
                  key: const ValueKey('coach_invite_url'),
                  textAlign: TextAlign.center,
                  style: AppText.secondary.copyWith(color: sheet.c.tx),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        key: const ValueKey('coach_invite_copy'),
                        onPressed: () async {
                          await Clipboard.setData(ClipboardData(text: url));
                          notices.show(l10n.linkCopied);
                        },
                        icon: const Icon(Icons.copy_rounded, size: 18),
                        label: Text(l10n.linkCopy),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        key: const ValueKey('coach_invite_share'),
                        onPressed: () => _share(sheet, url),
                        icon: const Icon(Icons.ios_share_rounded, size: 18),
                        label: Text(l10n.linkShare),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

Future<void> _share(BuildContext context, String url) async {
  final box = context.findRenderObject() as RenderBox?;
  await SharePlus.instance.share(
    ShareParams(
      uri: Uri.parse(url),
      sharePositionOrigin: box == null || !box.hasSize
          ? null
          : box.localToGlobal(Offset.zero) & box.size,
    ),
  );
}
