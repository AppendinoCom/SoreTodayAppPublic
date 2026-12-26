import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/settings/app_language.dart';
import '../domain/settings/app_prefs.dart';
import '../l10n/generated/app_localizations.dart';
import '../l10n/plan_texts_delegate.dart';
import 'plan_texts_provider.dart';
import 'prefs_provider.dart';

/// The phone's languages, the preferred one first, as tags (`de-AT`).
/// `PhoneLanguageKeeper` has them read again when the lifter changes them
/// while the app is open.
final phoneLanguagesProvider = Provider<List<String>>(
  (ref) => [
    for (final locale in PlatformDispatcher.instance.locales)
      locale.toLanguageTag(),
  ],
);

/// The language the app is shown in: the lifter's choice, else the
/// phone's.
final appLanguageProvider = Provider<AppLanguage>((ref) {
  final chosen = ref.watch(
    prefsProvider.select((prefs) => prefs.value?.language),
  );
  return chosen ?? AppLanguage.forPhone(ref.watch(phoneLanguagesProvider));
});

/// The app's texts where no widget is there to ask: notifications, the
/// watch, the lock screen.
final appTextsProvider = Provider<AppLocalizations>((ref) {
  final code = ref.watch(appLanguageProvider).code;
  final plans = ref.watch(planTextsProvider).unwrapPrevious().value;
  if (plans != null) keepPlanTexts(code, plans);
  return lookupAppLocalizations(Locale(code));
});
