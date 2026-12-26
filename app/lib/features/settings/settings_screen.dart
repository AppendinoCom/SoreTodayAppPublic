import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/prefs_provider.dart';
import '../../domain/settings/app_prefs.dart';
import '../../domain/settings/profile_sections.dart';
import '../../hosting/hosting.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/glass/glass.dart';
import '../common/tab_header.dart';
import 'about_sections.dart';
import 'account/account_section.dart';
import 'body_section.dart';
import 'data_section.dart';
import 'focus/focus_row.dart';
import 'gym_section.dart';
import 'gps_section.dart';
import 'heart_rate_section.dart';
import 'reminder_section.dart';
import 'settings_sections.dart';
import 'training_profile_section.dart';
import 'wellness/wellness_profile_row.dart';

/// The Profile tab: the lifter's account and app focus, training profile,
/// gyms and week, the care of their data, then everything about how the
/// app behaves; Wellness focus shows only what matters without workouts.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final prefs = ref.watch(prefsProvider).value ?? const AppPrefs();
    return TabScaffold.collapsing(
      title: l10n.tabProfile,
      body: _list(context, l10n, prefs, ref.watch(hostedPartProvider)),
    );
  }

  Widget _list(
    BuildContext context,
    AppLocalizations l10n,
    AppPrefs prefs,
    HostedPart hosted,
  ) {
    final bars = MediaQuery.paddingOf(context);
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: EdgeInsets.only(top: bars.top),
          sliver: SliverToBoxAdapter(child: TabHeader(title: l10n.tabProfile)),
        ),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(20, 8, 20, 28 + bars.bottom),
          sliver: _sections(prefs, hosted),
        ),
      ],
    );
  }

  /// The sections of the focus (docs/APP_FOCUS.md 5.2): who the lifter
  /// is and what the app is for first, where they train, then their data,
  /// then how the app behaves.
  Widget _sections(AppPrefs prefs, HostedPart hosted) => SliverList.list(
    children: [
      for (final section in profileSections(prefs.focus))
        _section(section, prefs, hosted),
    ],
  );

  Widget _section(ProfileSection section, AppPrefs prefs, HostedPart hosted) =>
      switch (section) {
        ProfileSection.account => const AccountSection(),
        ProfileSection.appFocus => const AppFocusRow(),
        ProfileSection.trainingProfile => const TrainingProfileSection(),
        ProfileSection.gyms => const GymSection(),
        ProfileSection.reminders => ReminderSection(prefs: prefs),
        // Everything about Wellness, the health store included, lives behind
        // this one row.
        ProfileSection.wellness => const WellnessProfileRow(),
        ProfileSection.body => BodySection(prefs: prefs),
        ProfileSection.data => const DataSection(),
        ProfileSection.heartRate => const HeartRateSection(),
        ProfileSection.gps => const GpsSection(),
        ProfileSection.appearance => AppearanceSection(prefs: prefs),
        ProfileSection.units => UnitsSection(prefs: prefs),
        ProfileSection.timer => TimerSection(prefs: prefs),
        ProfileSection.workout => WorkoutSection(prefs: prefs),
        ProfileSection.plates => PlatesSection(prefs: prefs),
        ProfileSection.program => ProgramSection(prefs: prefs),
        ProfileSection.hosted => hosted.profileSection(),
        ProfileSection.about => const AboutSection(),
      };
}
