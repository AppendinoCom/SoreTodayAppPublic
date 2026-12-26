import 'cardio_modality.dart';
import 'cardio_paces.dart';
import 'cardio_session.dart';
import 'cardio_suggestion.dart';
import 'session_builder.dart';
import 'weekly_mix.dart';

/// The cardio the lifter's plan holds for today, [type] on [modality] for
/// [minutes], as today's suggestion: their plan wins over the app's own
/// pick, even an activity left out of "Activities I do". With [easyOnly]
/// (after a hard or long session today, or Readiness) a hard or long one
/// is done easy, on the same activity and for the same time. [built] is
/// the session the lifter built from blocks: it stays as it is.
CardioSuggestion suggestPlannedCardio(
  CardioContext context, {
  required CardioSessionType type,
  required CardioModality modality,
  required int minutes,
  CardioSession? built,
  bool easyOnly = false,
}) {
  final easy = easyOnly && (type.isHard || type == CardioSessionType.long);
  final mix = weeklyMix(context.prefs, context.history, context.now);
  final paces = pacesFor(
    modality,
    context.history.expand((a) => a.efforts),
    now: context.now,
  );
  return CardioSuggestion(
    session: built != null && !easy
        ? built
        : buildSession(
            easy ? CardioSessionType.easy : type,
            modality,
            minutes: minutes,
            paces: paces,
            focus: context.prefs.focus,
          ),
    reason: SuggestionReason.planned,
    progress: weekProgress(context.history, mix, context.now),
    paces: modality.paceStyle == PaceStyle.none ? null : paces,
  );
}
