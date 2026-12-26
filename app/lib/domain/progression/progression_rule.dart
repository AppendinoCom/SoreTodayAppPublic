/// How the sessions of an exercise lead to the next one. A routine or a
/// program day names a rule for all its exercises, a slot may name its own;
/// which of the two is in force tells `ruleOf`.
enum ProgressionRule {
  /// No rule: the plain tips from the lifter's best sets.
  none('none'),

  /// One step heavier after every session that made all its reps.
  linear('linear'),

  /// Reps first, from the bottom of the range to its top, then weight.
  doubleProgression('double'),

  /// Linear with an open last set, which may earn a double step; a single
  /// miss already takes weight off.
  greyskull('greyskull'),

  /// For an exercise logged by time: a little longer after every session
  /// that held it.
  time('time');

  const ProgressionRule(this.jsonName);

  /// The rule as the documents of routines and slots write it. The API and
  /// the web read the same word, so it stays when a value is renamed here.
  final String jsonName;

  /// The rules to choose from for a whole routine or day. [time] is not
  /// one: a timed exercise gets it under any of these.
  static const forRoutine = [none, linear, doubleProgression, greyskull];

  /// The rule stored as [name]; `null` where nothing is stored, which on a
  /// slot means "as the routine". A rule of a newer version reads as
  /// [none]: plain tips do less harm than the advice of a wrong rule.
  static ProgressionRule? fromJson(Object? name) => name == null
      ? null
      : values.firstWhere((rule) => rule.jsonName == name, orElse: () => none);
}
