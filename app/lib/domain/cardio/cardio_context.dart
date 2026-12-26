import 'cardio_log.dart';
import 'cardio_modality.dart';
import 'cardio_prefs.dart';

/// Legs below this freshness get no hard or long session.
const tiredLegs = 0.6;

/// Legs below this get only a recovery session.
const spentLegs = 0.35;

/// Everything the suggestion is worked out from.
class CardioContext {
  const CardioContext({
    required this.now,
    required this.available,
    this.prefs = const CardioPrefs(),
    this.history = const [],
    this.legFreshness = 1,
    this.legsNeededSoon = false,
  });

  final DateTime now;

  /// What the lifter can train on today (`availableModalities`).
  final Set<CardioModality> available;
  final CardioPrefs prefs;

  /// Cardio done before, oldest first.
  final List<CardioActivity> history;

  /// How fresh the legs are after lifting, 0 (spent) to 1 (fresh): the
  /// least fresh of quads, hamstrings, glutes and calves.
  final double legFreshness;

  /// A key activity or a race on the legs is within its protected 48
  /// hours (`isProtecting`): today stays easy and spares them.
  final bool legsNeededSoon;
}
