import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../app/routes.dart';
import '../../data/onboarding_providers.dart';
import '../../domain/site_links.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/exercise_video.dart' show openLinkProvider;
import 'settings_widgets.dart';
import 'source_code.dart';

/// The app's version and build number, as the store knows them.
final appVersionProvider = FutureProvider<({String version, String build})>((
  ref,
) async {
  final info = await PackageInfo.fromPlatform();
  return (version: info.version, build: info.buildNumber);
});

class AboutSection extends ConsumerWidget {
  const AboutSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final app = ref.watch(appVersionProvider).value;
    final source =
        ref.watch(sourceCodeProvider).value ?? ref.watch(appSourceProvider);
    final version = app == null
        ? null
        : l10n.settingsAboutVersionValue(app.version, app.build);
    return SettingsGroup(
      label: l10n.settingsGroupAbout,
      children: [
        SettingsTile(
          key: const ValueKey('settings_setup_again'),
          icon: Icons.flag_outlined,
          title: l10n.settingsSetupAgain,
          subtitle: l10n.settingsSetupAgainHint,
          onTap: () async {
            final router = GoRouter.of(context);
            await ref.read(onboardingProfileProvider.notifier).restart();
            router.go(onboardingRoute);
          },
        ),
        SettingsTile(
          icon: Icons.info_outline_rounded,
          title: l10n.settingsAboutVersion,
          value: version ?? '–',
        ),
        for (final (key, icon, title, link) in [
          (
            'settings_privacy',
            Icons.privacy_tip_outlined,
            l10n.settingsAboutPrivacy,
            SiteLinks.privacy,
          ),
          (
            'settings_terms',
            Icons.gavel_rounded,
            l10n.settingsAboutTerms,
            SiteLinks.terms,
          ),
          (
            'settings_support',
            Icons.help_outline_rounded,
            l10n.settingsAboutSupport,
            SiteLinks.support,
          ),
        ])
          SettingsTile(
            key: ValueKey(key),
            icon: icon,
            title: title,
            onTap: () => ref.read(openLinkProvider)(link),
          ),
        SettingsTile(
          key: const ValueKey('settings_health_notice'),
          icon: Icons.medical_information_outlined,
          title: l10n.settingsAboutHealth,
          subtitle: l10n.settingsAboutHealthHint,
        ),
        SettingsTile(
          icon: Icons.description_outlined,
          title: l10n.settingsAboutLicences,
          subtitle: l10n.settingsAboutLicencesHint,
          onTap: () => showLicensePage(
            context: context,
            useRootNavigator: true,
            applicationName: l10n.appName,
            applicationVersion: version,
          ),
        ),
        if (source != null && ref.watch(sourceLinkShownProvider))
          SettingsTile(
            key: const ValueKey('settings_source_code'),
            icon: Icons.code_rounded,
            title: l10n.settingsAboutSource,
            subtitle: l10n.settingsAboutSourceHint(sourceLabel(source)),
            onTap: () => ref.read(openLinkProvider)(source),
          ),
      ],
    );
  }
}
