import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../data/account/server_connection.dart';
import '../../../domain/account/data_home.dart';
import '../../../domain/site_links.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/exercise_video.dart' show openLinkProvider;

/// What signing in means, read before the ways in: it agrees to the terms,
/// and the privacy policy says what is kept. Another server (ADR 0003) is
/// somebody else's, so our policy does not speak for it.
class SignInTerms extends ConsumerWidget {
  const SignInTerms({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final connection = ref.watch(serverConnectionProvider);
    final server = connection.server;
    final elsewhere =
        connection.choice.home == DataHome.otherServer && server != null;
    Widget link(String key, String label, Uri page) => TextButton(
      key: ValueKey(key),
      onPressed: () => ref.read(openLinkProvider)(page),
      style: TextButton.styleFrom(padding: EdgeInsets.zero),
      child: Text(label),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            elsewhere
                ? l10n.accountTermsNoteOther(server.name)
                : l10n.accountTermsNote,
            style: AppText.caption.copyWith(color: context.c.mu),
          ),
          Wrap(
            spacing: 20,
            children: [
              link('sign_in_terms', l10n.settingsAboutTerms, SiteLinks.terms),
              link(
                'sign_in_privacy',
                l10n.settingsAboutPrivacy,
                SiteLinks.privacy,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
