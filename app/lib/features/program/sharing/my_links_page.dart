import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../data/sharing/shares_api.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/glass/glass.dart';
import '../../settings/settings_widgets.dart';
import 'link_actions.dart';
import 'link_controller.dart';
import 'my_links_controller.dart';

/// Every public link the lifter made, to open, copy or revoke.
class MyLinksPage extends ConsumerWidget {
  const MyLinksPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final links = ref.watch(myLinksProvider);
    final refusal = linkRefusal(ref, l10n);
    return PageScaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(title: Text(l10n.shareMyLinks)),
      body: Builder(
        builder: (context) => RefreshIndicator(
          onRefresh: () => ref.refresh(myLinksProvider.future),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              20,
              8,
              20,
              32,
            ).underBars(context),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 0, 4, 20),
                child: Text(
                  refusal ?? l10n.myLinksIntro,
                  style: AppText.secondary.copyWith(color: c.mu),
                ),
              ),
              if (refusal == null)
                ...switch (links) {
                  AsyncData(value: final list?) => [MyLinkList(links: list)],
                  AsyncError() => [
                    Text(
                      l10n.myLinksFailed,
                      style: AppText.bodySm.copyWith(color: c.rd),
                    ),
                  ],
                  _ => [
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Center(
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: c.ac,
                        ),
                      ),
                    ),
                  ],
                },
            ],
          ),
        ),
      ),
    );
  }
}

/// The links, under a count of them.
class MyLinkList extends ConsumerWidget {
  const MyLinkList({required this.links, super.key});

  final List<PublicLink> links;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final locale = Localizations.localeOf(context).toLanguageTag();
    if (links.isEmpty) {
      return SettingsGroup(
        label: l10n.myLinksCount(0),
        children: [
          SettingsTile(icon: Icons.link_off_rounded, title: l10n.myLinksEmpty),
        ],
      );
    }
    return SettingsGroup(
      // The page is titled My links; the group says how many there are.
      label: l10n.myLinksCount(links.length),
      children: [
        for (final link in links)
          SettingsTile(
            key: ValueKey('my_link_${link.id}'),
            icon: link.listed ? Icons.public_rounded : Icons.link_rounded,
            title: link.name,
            subtitle: [
              link.isProgram ? l10n.myLinksProgram : l10n.myLinksRoutines,
              link.listed ? l10n.myLinksListed : l10n.myLinksLinkOnly,
              DateFormat.yMMMd(locale).format(link.updatedAt.toLocal()),
            ].join(' · '),
            onTap: () => showLinkOf(context, link),
            trailing: IconButton(
              key: ValueKey('my_link_revoke_${link.id}'),
              tooltip: l10n.linkRevoke,
              icon: Icon(Icons.delete_outline_rounded, color: c.rd),
              onPressed: () => revokeLink(context, ref, link),
            ),
          ),
      ],
    );
  }
}
