import '../model/planned_set.dart';
import '../model/slot.dart';

/// A slot's plan at a glance: "2 warm-ups, 3 x 8-10, RIR 1, drop set".
class SlotSummary {
  const SlotSummary({
    required this.warmupCount,
    required this.workingCount,
    required this.repLabels,
    required this.extensions,
    this.rirMin,
    this.rirMax,
    this.percent,
    this.band,
  });

  factory SlotSummary.of(Slot slot) {
    final working = [
      for (final set in slot.sets)
        if (set.type == SetType.working) set,
    ];
    final rirs = [for (final set in working) ?set.rir];
    return SlotSummary(
      warmupCount: slot.sets.where((s) => s.type == SetType.warmup).length,
      workingCount: working.length,
      repLabels: {for (final set in working) ?set.reps?.label}.toList(),
      rirMin: rirs.isEmpty ? null : rirs.reduce((a, b) => a < b ? a : b),
      rirMax: rirs.isEmpty ? null : rirs.reduce((a, b) => a > b ? a : b),
      percent: slot.usesPercent
          ? PercentTarget.spanning([for (final set in working) ?set.percent])
          : null,
      extensions: {
        for (final set in slot.sets)
          if (set.type != SetType.warmup && set.type != SetType.working)
            set.type,
      }.toList(),
      band: slot.inputMode == SetInputMode.choice ? slot.choices?.target : null,
    );
  }

  final int warmupCount;
  final int workingCount;

  /// The distinct rep targets of the working sets, in set order.
  final List<String> repLabels;

  /// Lowest and highest target RIR of the working sets, if any has one.
  final num? rirMin;
  final num? rirMax;

  /// From the lowest to the highest percentage of the one-rep max the
  /// working sets are planned at, if any is.
  final PercentTarget? percent;

  /// The kinds of set extensions after the working sets.
  final List<SetType> extensions;

  /// The value of the slot's list the plan aims at, e.g. the band.
  final String? band;
}
