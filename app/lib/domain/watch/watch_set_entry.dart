import '../cardio/cardio_metrics.dart';
import '../model/workout.dart';
import '../workout_sheet/set_entry.dart';
import 'watch_event.dart';

/// What the phone logs for a set the watch sent [values] for. A cardio
/// segment the phone logged already (its own timer ended it, GPS measured
/// it) keeps what the watch did not measure: its distance and its details
/// (incline, climb, splits); the watch adds its heart rate, zone time and
/// effort. Any other set takes the watch's values as they are, but no
/// RIR when the workout does not track effort ([tracksEffort]): a watch
/// may still hold one picked before effort was turned off.
SetEntry watchEntryOf(
  WatchSetValues values, {
  LoggedSet? logged,
  bool tracksEffort = true,
}) {
  final heart = CardioMetrics(
    heartRate: values.heartRate,
    maxHeartRate: values.maxHeartRate,
    zoneSeconds: values.zoneSeconds,
    effort: values.effort,
  );
  final measured = heart.isEmpty ? null : heart;
  final old = logged?.cardio;
  final isCardio = measured != null || old != null;
  return SetEntry(
    weight: values.weight,
    weightText: values.weightText,
    reps: values.reps,
    seconds: values.seconds,
    meters: isCardio ? logged?.meters ?? values.meters : values.meters,
    rir: tracksEffort ? values.rir : null,
    cardio: measured == null ? old : mergeMetrics(old, measured),
  );
}
