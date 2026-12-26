import 'dart:convert';

/// The texts of the ready-made plans in one language: names of days and
/// weeks, notes, descriptions (`assets/plan_texts/XX.json`). Plans are
/// stored in English, a lifter's copy too, so a text is known again by its
/// English words and only ever shown.
class PlanTexts {
  const PlanTexts([this._byEnglish = const {}]);

  factory PlanTexts.decode(String text) =>
      PlanTexts((jsonDecode(text) as Map<String, Object?>).cast());

  /// Those of English: every text as it is stored.
  static const none = PlanTexts();

  final Map<String, String> _byEnglish;

  bool get isEmpty => _byEnglish.isEmpty;

  /// Names many lifters give a routine of their own.
  static final _everyday = RegExp(
    r'^(push|pull|legs|(upper|lower|full) ?(body)?)( [a-f\d])?$',
    caseSensitive: false,
  );

  /// A text of a program, paragraph by paragraph: a lifter may have added
  /// one of their own.
  String of(String text) =>
      _byEnglish.isEmpty ? text : text.split('\n\n').map(_known).join('\n\n');

  /// The name of a routine or a workout, which may be the lifter's own word
  /// for it and then stays as they wrote it.
  String ofRoutine(String name) =>
      _everyday.hasMatch(name.trim()) ? name : of(name);

  String _known(String paragraph) => _byEnglish[paragraph] ?? paragraph;
}
