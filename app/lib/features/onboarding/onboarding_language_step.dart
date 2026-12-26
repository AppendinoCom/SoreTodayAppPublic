import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/language_providers.dart';
import '../../domain/settings/app_language.dart';
import '../../l10n/generated/app_localizations.dart';
import '../settings/language/language_list.dart';
import 'onboarding_controller.dart';
import 'onboarding_widgets.dart';

/// The very first question: the language of the app. The phone's is
/// picked already, a tap on another shows the app in it at once, and
/// *Continue* goes on. Profile > Appearance changes it later.
class LanguageStep extends ConsumerWidget {
  const LanguageStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(onboardingControllerProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
            children: [
              StepHeading(
                title: l10n.obLanguageTitle,
                hint: l10n.obLanguageHint,
              ),
              const SizedBox(height: 22),
              LanguageList<AppLanguage>(
                options: [
                  for (final language in AppLanguage.values)
                    (language, language.ownName),
                ],
                selected: ref.watch(appLanguageProvider),
                onPicked: controller.chooseLanguage,
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: FilledButton(
            key: const ValueKey('ob_language_continue'),
            onPressed: controller.next,
            child: Text(l10n.obContinue),
          ),
        ),
      ],
    );
  }
}
