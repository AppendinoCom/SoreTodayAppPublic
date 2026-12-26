import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../data/prefs_provider.dart';
import '../../../domain/settings/app_prefs.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/glass/glass.dart';
import '../settings_widgets.dart';
import 'language_list.dart';

/// Profile > Appearance > Language: the row with the language now, which
/// opens the list.
class LanguageTile extends ConsumerWidget {
  const LanguageTile({required this.prefs, super.key});

  final AppPrefs prefs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return SettingsTile(
      key: const Key('settings_language'),
      icon: Icons.language_rounded,
      color: c.bl,
      tint: c.bll,
      title: l10n.settingsLanguage,
      subtitle: prefs.language?.ownName ?? l10n.settingsLanguagePhone,
      onTap: () => Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => const LanguagePage())),
    );
  }
}

/// The phone's language, or one of the app's under its own name.
class LanguagePage extends ConsumerWidget {
  const LanguagePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final prefs = ref.watch(prefsProvider).value ?? const AppPrefs();
    return PageScaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(title: Text(l10n.settingsLanguage)),
      body: Builder(
        // Below the scaffold: its context knows the room the bars take.
        builder: (context) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32).underBars(context),
          children: [
            LanguageList<AppLanguage?>(
              options: [
                (null, l10n.settingsLanguagePhone),
                for (final language in AppLanguage.values)
                  (language, language.ownName),
              ],
              selected: prefs.language,
              onPicked: (language) => ref
                  .read(prefsProvider.notifier)
                  .set(AppPrefs.keyLanguage, language?.code),
            ),
          ],
        ),
      ),
    );
  }
}
