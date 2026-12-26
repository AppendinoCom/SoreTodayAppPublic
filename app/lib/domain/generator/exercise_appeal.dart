import '../profile/exercise_preference.dart';
import '../profile/training_profile.dart';
import 'exercise_use.dart';

/// How much more or less the smart workout wants an exercise than its
/// plain score says, from what the lifter marked and how much variety
/// they like. Added to the generator's score, where a staple scores about
/// 1.5 and the seed moves a score by up to 0.3.
class ExerciseAppeal {
  const ExerciseAppeal({
    required this.preferences,
    required this.variety,
    required this.use,
    required this.now,
  });

  final ExercisePreferences preferences;
  final ExerciseVariety variety;
  final Map<String, ExerciseUse> use;
  final DateTime now;

  static const favoriteBonus = 1.2;
  static const lessPenalty = 1.0;

  /// The exercises never to pick.
  Set<String> get excluded => preferences.marked(ExercisePreference.never);

  /// What to add to the score of [exerciseId].
  double of(String exerciseId) {
    var appeal = switch (preferences.of(exerciseId)) {
      ExercisePreference.favorite => favoriteBonus,
      ExercisePreference.less => -lessPenalty,
      _ => 0.0,
    };
    final known = use[exerciseId];
    if (known == null) {
      // Something new is welcome to a lifter who likes variety.
      if (variety == ExerciseVariety.high) appeal += 0.2;
      return appeal;
    }
    final days = now.difference(known.lastAt).inHours / 24;
    switch (variety) {
      case ExerciseVariety.low:
        // The same lifts, session after session.
        appeal += 0.4;
      case ExerciseVariety.medium:
        if (days < 4) appeal -= 0.5 * (1 - days / 4);
      case ExerciseVariety.high:
        if (days < 10) appeal -= 1.0 * (1 - days / 10);
    }
    return appeal;
  }
}
