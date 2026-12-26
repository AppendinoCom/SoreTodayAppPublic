import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../domain/builtin/plan_texts.dart';
import 'generated/app_localizations.dart';

/// The plan texts of each language that was loaded, by its code.
final _loaded = <String, PlanTexts>{};

/// Keeps [texts] for the language [code], also where no widget is there to
/// load them (`appTextsProvider`).
void keepPlanTexts(String code, PlanTexts texts) => _loaded[code] = texts;

/// Puts the texts of the ready-made plans next to the app's own. New ones
/// have every widget that shows a text built again.
class PlanTextsDelegate extends LocalizationsDelegate<PlanTexts> {
  const PlanTextsDelegate(this.texts);

  final PlanTexts texts;

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<PlanTexts> load(Locale locale) {
    keepPlanTexts(locale.languageCode, texts);
    return SynchronousFuture(texts);
  }

  @override
  bool shouldReload(PlanTextsDelegate old) => old.texts != texts;
}

/// What a ready-made plan says, in the language of the texts around it. The
/// stored plan stays English: these are for showing only, never for a field
/// the lifter edits.
extension PlanWords on AppLocalizations {
  PlanTexts get _plans => _loaded[localeName] ?? PlanTexts.none;

  /// The name of a program, day or week, a note, a description.
  String plan(String text) => _plans.of(text);

  /// The name of a routine or a workout.
  String routineName(String name) => _plans.ofRoutine(name);
}
