import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../data/body_weight_providers.dart';
import '../../data/prefs_provider.dart';
import '../../domain/body_weight/body_weight.dart';
import '../../domain/settings/app_prefs.dart';
import '../../l10n/generated/app_localizations.dart';
import '../body_weight/body_weight_text.dart';
import 'settings_text_dialog.dart';
import 'settings_widgets.dart';

/// Profile → Body in Wellness focus (docs/APP_FOCUS.md 5.2): the birth
/// year, and the way to body weight and measurements, which Progress
/// carries in Workouts focus.
class BodySection extends ConsumerWidget {
  const BodySection({required this.prefs, super.key});

  final AppPrefs prefs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final weighIns = ref.watch(weighInsProvider).value ?? const [];
    final last = latestWeighInChange(weighIns, goal: prefs.bodyWeightGoal);
    return SettingsGroup(
      label: l10n.fcBodyGroup,
      children: [
        SettingsTile(
          key: const Key('settings_body_birth_year'),
          icon: Icons.cake_outlined,
          color: c.acd,
          tint: c.acl,
          title: l10n.heartZonesBirthYear,
          value: prefs.birthYear?.toString() ?? '–',
          onTap: () => editSettingText(
            context,
            title: l10n.heartZonesBirthYear,
            initial: prefs.birthYear?.toString(),
            onSaved: (text) => ref
                .read(prefsProvider.notifier)
                .set(AppPrefs.keyBirthYear, int.tryParse(text)),
          ),
        ),
        SettingsTile(
          key: const Key('settings_body_weight'),
          icon: Icons.monitor_weight_outlined,
          color: c.pu,
          tint: c.pul,
          title: l10n.fcBodyWeight,
          value: last == null
              ? null
              : bodyWeightLabel(l10n, prefs.weightUnit, last.weighIn.kilograms),
          subtitle: last == null ? l10n.fcBodyWeightNone : null,
          onTap: () => context.push(bodyWeightRoute),
        ),
      ],
    );
  }
}
