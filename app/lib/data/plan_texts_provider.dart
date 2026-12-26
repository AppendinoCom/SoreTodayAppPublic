import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/builtin/plan_texts.dart';
import '../domain/settings/app_language.dart';
import 'exercise_translation_providers.dart';
import 'language_providers.dart';

/// The texts of the ready-made plans in the app's language; without its
/// file they are in English.
final planTextsProvider = FutureProvider<PlanTexts>((ref) async {
  final language = ref.watch(appLanguageProvider);
  if (language == AppLanguage.en) return PlanTexts.none;
  final read = ref.watch(libraryFileProvider);
  try {
    return PlanTexts.decode(
      await read('assets/plan_texts/${language.code}.json'),
    );
  } on Object catch (error) {
    debugPrint('Plan texts not read in ${language.code}: $error');
    return PlanTexts.none;
  }
});
