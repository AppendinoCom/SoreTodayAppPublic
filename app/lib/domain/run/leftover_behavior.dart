import 'week_leftover.dart';

/// What happens when a program week ends with days left (ADR 0007): the
/// synced setting `program.weekLeftover`.
enum LeftoverBehavior {
  /// A card on Today asks. The default.
  ask('ask'),

  /// Go on with the week's open days as if nothing happened.
  carryOn('carry_on'),

  /// Skip the rest of the week and start the next one.
  nextWeek('next_week');

  const LeftoverBehavior(this.value);

  /// How the setting stores it.
  final String value;

  static const settingKey = 'program.weekLeftover';

  static LeftoverBehavior of(Object? value) => LeftoverBehavior.values
      .firstWhere((behavior) => behavior.value == value, orElse: () => ask);
}

/// How the lifter answered the leftover question last: the synced setting
/// `program.weekLeftoverAnswer`. It concerns one situation, named by
/// [WeekLeftover.keyOf].
class LeftoverAnswer {
  const LeftoverAnswer({
    required this.key,
    required this.carryOn,
    required this.day,
  });

  /// `null` for anything that is not a well-formed answer.
  static LeftoverAnswer? of(Object? json) {
    if (json is! Map) return null;
    final key = json['key'], answer = json['answer'], day = json['day'];
    if (key is! String || day is! String) return null;
    if (answer != 'carry_on' && answer != 'later') return null;
    return LeftoverAnswer(key: key, carryOn: answer == 'carry_on', day: day);
  }

  static const settingKey = 'program.weekLeftoverAnswer';

  final String key;

  /// "Do Day 4": the week goes on and nobody asks again. Otherwise the
  /// question was put off until the day after [day].
  final bool carryOn;

  /// The lifter's calendar day of the answer, `2026-12-21`.
  final String day;

  Map<String, Object?> toJson() => {
    'key': key,
    'answer': carryOn ? 'carry_on' : 'later',
    'day': day,
  };
}

/// What Today does about a leftover.
enum LeftoverPrompt {
  /// Nothing: no leftover, or it was answered.
  none,

  /// The card with the question.
  ask,

  /// Tell the lifter the run goes on with the week, once.
  carriedOn,

  /// Skip the rest of the week and tell the lifter, once.
  skipRest,
}

/// What to do about [leftover] (of run situation [key]) with the lifter's
/// [behavior] and last [answer], on the lifter's calendar day [today].
LeftoverPrompt leftoverPromptOf(
  WeekLeftover? leftover, {
  required String key,
  required LeftoverBehavior behavior,
  required LeftoverAnswer? answer,
  required String today,
}) {
  if (leftover == null) return LeftoverPrompt.none;
  final answered = answer?.key == key ? answer : null;
  if (answered != null && answered.carryOn) return LeftoverPrompt.none;
  return switch (behavior) {
    LeftoverBehavior.ask =>
      answered?.day == today ? LeftoverPrompt.none : LeftoverPrompt.ask,
    LeftoverBehavior.carryOn => LeftoverPrompt.carriedOn,
    LeftoverBehavior.nextWeek => LeftoverPrompt.skipRest,
  };
}
