import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/body_weight_providers.dart';
import '../../../domain/week_plan/calendar_day.dart';
import '../../../domain/wellness/biomarker_tile.dart';
import '../../../domain/wellness/biomarker_trend.dart';
import '../../../domain/wellness/biomarkers.dart';
import '../sleep/sleep_providers.dart';

/// What the biomarkers are read from: the stored days, the check-ins,
/// sleep needed and the weigh-ins. Empty while they load.
final biomarkerInputsProvider = Provider<BiomarkerInputs>(
  (ref) => BiomarkerInputs(
    sleep: ref.watch(sleepInputsProvider),
    weighIns: ref.watch(weighInsProvider).value ?? const [],
  ),
);

/// The tiles of a day (docs/WELLNESS.md part 8): each marker with a value
/// up to it.
final biomarkerTilesProvider =
    Provider.family<List<BiomarkerTile>, CalendarDay>(
      (ref, day) => biomarkerTilesOf(ref.watch(biomarkerInputsProvider), day),
    );

/// One marker's tile for a day; `null` without a value up to it.
final biomarkerTileProvider =
    Provider.family<BiomarkerTile?, (Biomarker, CalendarDay)>(
      (ref, key) =>
          biomarkerTileOf(key.$1, ref.watch(biomarkerInputsProvider), key.$2),
    );

/// A marker's trend over a range ending on a day.
final markerTrendProvider =
    Provider.family<MarkerTrend, (Biomarker, CalendarDay, TrendSpan)>(
      (ref, key) => markerTrendOf(
        key.$1,
        ref.watch(biomarkerInputsProvider),
        key.$2,
        key.$3,
      ),
    );
