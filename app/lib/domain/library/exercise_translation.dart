import 'dart:convert';

import 'package:collection/collection.dart';

import '../builtin/plan_texts.dart';
import '../model/exercise.dart';

/// The names of the library's exercises in one language, by library id
/// (`assets/library/names/XX.json`).
Map<String, String> decodeExerciseNames(String text) =>
    (jsonDecode(text) as Map<String, Object?>).cast<String, String>();

/// The steps of the library's exercises in one language, by library id
/// (`assets/library/steps/XX.json`).
Map<String, List<String>> decodeExerciseSteps(String text) => {
  for (final MapEntry(:key, :value)
      in (jsonDecode(text) as Map<String, Object?>).entries)
    key: (value! as List<Object?>).cast<String>(),
};

/// [exercises] with the library's ones named by [names] and those a program
/// brought by [plans]. One the lifter made keeps the name it was given.
Map<String, Exercise> translatedExercises(
  Map<String, Exercise> exercises,
  Map<String, String> names, [
  PlanTexts plans = PlanTexts.none,
]) => names.isEmpty && plans.isEmpty
    ? exercises
    : {
        for (final MapEntry(:key, :value) in exercises.entries)
          key: switch (value.source) {
            ExerciseSource.library => _named(value, names[value.libraryId]),
            ExerciseSource.program => _named(value, plans.of(value.name)),
            _ => value,
          },
      };

Exercise _named(Exercise exercise, String? name) =>
    name == null || name == exercise.name ? exercise : exercise.shownAs(name);

/// The steps of [exercise] as the lifter reads them: [translated] while the
/// exercise has the library's own ([english]), else those it has.
List<String> shownStepsOf(
  Exercise exercise, {
  required List<String>? english,
  required List<String>? translated,
}) =>
    translated != null &&
        english != null &&
        const ListEquality<String>().equals(english, exercise.instructions)
    ? translated
    : exercise.instructions;
