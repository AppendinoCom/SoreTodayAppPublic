import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../data/account/coach_api.dart';
import '../../data/account/plan_manager_providers.dart';
import '../../data/sync/account_http.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/glass/glass.dart';
import '../common/notice/notice.dart';
import '../program/run_widgets.dart';

/// What the invite behind a token says, read once; `null` without an
/// account.
final _invitePreviewProvider = FutureProvider.autoDispose
    .family<InvitePreview?, String>((ref, token) async {
      final api = ref.watch(coachApiProvider);
      return api?.previewInvite(token);
    });

/// A coach's invite opened in the app: who invites, and accepting it with
/// the account the app is signed in to.
class InvitePage extends ConsumerWidget {
  const InvitePage({required this.token, super.key});

  final String? token;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final token = this.token;
    final preview = token == null
        ? const AsyncData<InvitePreview?>(null)
        : ref.watch(_invitePreviewProvider(token));
    final Widget body = switch (preview) {
      AsyncData(value: null) when ref.watch(coachApiProvider) == null =>
        _Message(l10n.inviteNeedsAccount),
      AsyncData(value: final p?) => _Invite(token: token!, preview: p),
      AsyncError(error: SyncFailure(code: 'own_invite')) => _Message(
        l10n.inviteOwn,
      ),
      AsyncLoading() => Center(child: CircularProgressIndicator(color: c.ac)),
      _ => _Message(l10n.inviteInvalid),
    };
    return PageScaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(title: Text(l10n.inviteTitle)),
      body: Builder(
        // Below the scaffold: its context knows the room the bars take.
        builder: (context) => ListView(
          key: const ValueKey('invite_page'),
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24).underBars(context),
          children: [body],
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message(this.text);

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: AppText.bodyLg.copyWith(color: context.c.mu));
}

class _Invite extends ConsumerStatefulWidget {
  const _Invite({required this.token, required this.preview});

  final String token;
  final InvitePreview preview;

  @override
  ConsumerState<_Invite> createState() => _InviteState();
}

class _InviteState extends ConsumerState<_Invite> {
  var _busy = false;

  Future<void> _accept() async {
    final l10n = AppLocalizations.of(context);
    final notices = Notices.of(context);
    final navigator = Navigator.of(context);
    setState(() => _busy = true);
    try {
      await ref.read(coachApiProvider)!.acceptInvite(widget.token);
    } on Object {
      if (mounted) setState(() => _busy = false);
      notices.show(l10n.inviteInvalid);
      return;
    }
    await ref.read(planManagerProvider.notifier).refresh();
    notices.show(l10n.inviteAccepted(widget.preview.coach));
    if (navigator.canPop()) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.inviteFrom(widget.preview.coach),
                style: AppText.cardTitle.copyWith(color: c.tx),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.inviteBody,
                style: AppText.bodySm.copyWith(color: c.mu),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        FilledButton(
          key: const ValueKey('invite_accept'),
          onPressed: _busy || widget.preview.alreadyConnected ? null : _accept,
          child: Text(l10n.inviteAccept),
        ),
      ],
    );
  }
}
