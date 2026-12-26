import 'package:material_ui/material_ui.dart';

import 'generated/app_localizations.dart';

/// The localizations every app shell (and every widget test) installs.
///
/// `flutter gen-l10n` on Flutter 3.47 still lists the delegates of
/// `package:flutter_localizations`, which localize the legacy
/// `package:flutter/material.dart`. The app runs on `package:material_ui`
/// (go_router 18 builds its pages with it), whose widgets look up
/// `material_ui`'s own `MaterialLocalizations`, so the app strings go first
/// and `material_ui` supplies Material, Cupertino and Widgets.
const List<LocalizationsDelegate<dynamic>> appLocalizationsDelegates = [
  AppLocalizations.delegate,
  ...GlobalMaterialLocalizations.delegates,
];
