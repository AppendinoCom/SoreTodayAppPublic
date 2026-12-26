import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../data/sharing/shares_api.dart';
import '../../../data/sharing/sharing_providers.dart';
import '../../../data/sync/account_http.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/notice/notice.dart';
import '../../settings/account/account_controller.dart';
import '../../settings/account/account_sheets.dart';
import 'my_links_controller.dart';

/// A plan to make a link of: what it is made of and what it is called.
@immutable
class LinkRequest {
  const LinkRequest(this.source, this.name);

  final LinkSource source;
  final String name;

  String get _key => switch (source) {
    ProgramSource(:final id) => 'program:$id',
    FolderSource(:final id) => 'folder:$id',
    RoutinesSource(:final ids) =>
      'routines:${(ids.toList()..sort()).join(',')}',
  };

  @override
  bool operator ==(Object other) => other is LinkRequest && other._key == _key;

  @override
  int get hashCode => _key.hashCode;
}

sealed class LinkState {
  const LinkState();
}

class LinkLoading extends LinkState {
  const LinkLoading();
}

class LinkFailed extends LinkState {
  const LinkFailed({this.notOnServer = false});

  /// The server does not have the plan yet (not synced).
  final bool notOnServer;
}

class LinkReady extends LinkState {
  const LinkReady(this.link);

  final PublicLink link;
}

/// Brings the server up to date with the device before a link is made, so
/// the link shows the plan as the lifter sees it.
final syncBeforeLinkProvider = Provider<Future<void> Function()>(
  (ref) =>
      () => ref.read(accountControllerProvider.notifier).syncNow(),
);

/// How long a link waits for that sync; a slow sync must not hold the sheet.
const linkSyncWait = Duration(seconds: 20);

/// The link of one plan: the one made before, or a new one. The device
/// syncs first, so the server's copy is the plan as the lifter sees it.
final linkControllerProvider = NotifierProvider.autoDispose
    .family<LinkController, LinkState, LinkRequest>(LinkController.new);

class LinkController extends Notifier<LinkState> {
  LinkController(this.request);

  final LinkRequest request;

  @override
  LinkState build() {
    // After the build: the sync changes the account's state, and a provider
    // may not change another while it is being built.
    unawaited(Future.microtask(_open));
    return const LinkLoading();
  }

  SharesApi? get _api => ref.read(sharesApiProvider);

  Future<void> _open() async {
    final api = _api;
    if (api == null) {
      state = const LinkFailed();
      return;
    }
    try {
      await ref
          .read(syncBeforeLinkProvider)()
          .timeout(linkSyncWait, onTimeout: () {});
      final known = await api.list();
      final made = known.where((link) => link.isOf(request.source)).firstOrNull;
      final link = made ?? await api.create(request.source, name: request.name);
      if (made == null) ref.invalidate(myLinksProvider);
      state = LinkReady(link);
    } on SyncFailure catch (failure) {
      state = LinkFailed(notOnServer: failure.detail == 404);
    } on Object catch (error) {
      // Whatever went wrong, the sheet says so instead of waiting forever.
      debugPrint('Link failed: ${error.runtimeType}');
      state = const LinkFailed();
    }
  }

  Future<void> setListed(bool listed) =>
      _change((api, id) => api.setListed(id, listed: listed));

  Future<bool> refresh() => _change((api, id) => api.refresh(id));

  Future<bool> _change(
    Future<PublicLink> Function(SharesApi api, String id) change,
  ) async {
    final api = _api;
    if (state case LinkReady(:final link) when api != null) {
      try {
        state = LinkReady(await change(api, link.id));
        ref.invalidate(myLinksProvider);
        return true;
      } on Exception {
        return false;
      }
    }
    return false;
  }
}

/// Asks, then revokes [link]; the sheet of [request] closes after.
Future<void> revokeLink(
  BuildContext context,
  WidgetRef ref,
  PublicLink link, {
  LinkRequest? request,
}) async {
  final l10n = AppLocalizations.of(context);
  final notices = Notices.of(context);
  final navigator = Navigator.of(context);
  final agreed = await showModalBottomSheet<bool>(
    context: context,
    useRootNavigator: true,
    useSafeArea: true,
    builder: (context) => AccountSheet(
      title: l10n.linkRevokeTitle(link.name),
      body: l10n.linkRevokeBody,
      children: [
        FilledButton(
          key: const ValueKey('link_revoke_confirm'),
          onPressed: () => Navigator.of(context).pop(true),
          style: FilledButton.styleFrom(
            backgroundColor: context.c.rd,
            foregroundColor: context.c.onAccent,
          ),
          child: Text(l10n.linkRevoke),
        ),
        const SizedBox(height: 4),
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.settingsDataConfirmCancel),
        ),
      ],
    ),
  );
  if (agreed != true) return;
  final api = ref.read(sharesApiProvider);
  try {
    await api?.revoke(link.id);
    ref.invalidate(myLinksProvider);
    notices.show(l10n.linkRevoked);
    if (request != null && navigator.canPop()) navigator.pop();
  } on Exception {
    notices.error(l10n.linkFailed);
  }
}
