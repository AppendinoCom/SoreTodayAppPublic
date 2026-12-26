import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/language_providers.dart';
import '../data/plan_texts_provider.dart';
import '../data/prefs_provider.dart';
import '../domain/builtin/plan_texts.dart';
import '../domain/settings/app_prefs.dart';
import '../l10n/app_localizations_delegates.dart';
import '../l10n/generated/app_localizations.dart';
import '../l10n/plan_texts_delegate.dart';
import 'router.dart';
import 'theme.dart';
import 'theme/script_fonts.dart';
import '../features/workout/watch/watch_offline.dart';
import '../features/coaching/coaching.dart';
import '../features/common/notice/notice.dart';
import '../features/launch/launch_splash.dart';
import '../features/settings/calendar_keeper.dart';
import '../features/settings/language/phone_language_keeper.dart';
import '../features/wellness/wellness.dart';

class SoreTodayApp extends ConsumerWidget {
  const SoreTodayApp({super.key, this.playLaunchAnimation = false});

  /// Plays the launch animation over the first screen; only a real start
  /// asks for it, tests pump the app without it.
  final bool playLaunchAnimation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(prefsProvider).value ?? const AppPrefs();
    // At the root, not on Today: a hidden screen's subscriptions pause, and
    // the workout screen covers Today the moment the session starts.
    ref.watch(lighterSessionApplierProvider);
    final language = ref.watch(appLanguageProvider);
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      theme: appTheme(Brightness.light, language: language),
      darkTheme: appTheme(Brightness.dark, language: language),
      themeMode: switch (prefs.themeMode) {
        AppThemeMode.system => ThemeMode.system,
        AppThemeMode.light => ThemeMode.light,
        AppThemeMode.dark => ThemeMode.dark,
      },
      locale: Locale(language.code),
      localizationsDelegates: [
        PlanTextsDelegate(
          // Not those of the language before, while the new ones are read.
          ref.watch(planTextsProvider).unwrapPrevious().value ?? PlanTexts.none,
        ),
        ...appLocalizationsDelegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) {
        final app = NoticeHost(
          child: CoachPlanNotices(
            child: ReadinessAutoNotices(
              child: WatchConflictPrompt(
                navigator: () =>
                    ref.read(routerProvider).routerDelegate.navigatorKey,
                child: PhoneLanguageKeeper(
                  child: CalendarKeeper(child: AppBackground(child: child!)),
                ),
              ),
            ),
          ),
        );
        return ScriptLineRoom(
          language: language,
          child: playLaunchAnimation ? LaunchSplash(child: app) : app,
        );
      },
    );
  }
}
