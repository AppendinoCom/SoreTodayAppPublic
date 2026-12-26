/// What a week of a program is for. In an [intro] or a [deload] week the
/// lifter is not meant to reach the effort target: what is logged in it is
/// neither progress nor a regression.
enum WeekKind {
  /// A week of ordinary training.
  normal,

  /// A first, easy week to learn the movements and find the weights.
  intro,

  /// A lighter week to recover.
  deload;

  /// The kind named in a document; `null` for a missing or unknown one.
  static WeekKind? fromJson(Object? value) {
    for (final kind in values) {
      if (kind.name == value) return kind;
    }
    return null;
  }

  /// An intro or a deload week: its sets are not judged against the plan.
  bool get isEasy => this != normal;
}

final _deload = RegExp('deload', caseSensitive: false);
final _intro = RegExp(r'\bintro\b', caseSensitive: false);
final _test = RegExp(r'\btest(ing)?\b', caseSensitive: false);

/// Whether a week's label says it is there to test the maxima (`Max
/// Testing Week`). Such a week is trained like any other, but it says
/// nothing about what a usual one looks like.
bool isTestWeekLabel(String? label) => label != null && _test.hasMatch(label);

/// The kind a week's label suggests, for a week whose kind was never
/// chosen: one naming a deload is one, one naming an intro (`Intro Week`)
/// is one, anything else is normal.
WeekKind weekKindOfLabel(String? label) {
  if (label == null) return WeekKind.normal;
  if (_deload.hasMatch(label)) return WeekKind.deload;
  if (_intro.hasMatch(label)) return WeekKind.intro;
  return WeekKind.normal;
}
