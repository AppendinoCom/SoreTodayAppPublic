import '../settings/app_prefs.dart';

/// A heart-rate reading and where it came from.
typedef HeartReading = ({int bpm, String source, DateTime at});

/// How old a reading may be and still count.
const heartReadingFresh = Duration(seconds: 10);

/// The two devices a heart rate can come from.
enum HeartDevice { strap, watch }

/// Which device the heart rate comes from now under the settings, and
/// whether that is the stand-in because the preferred one is silent.
typedef HeartSourceUse = ({HeartDevice? device, bool isFallback});

/// The device to take the heart rate from under [source] (§4): Automatic
/// takes [primary] while it sends fresh readings and falls back to the
/// other while it does not; one source alone uses only its own; None
/// uses nothing.
HeartSourceUse heartSourceUse(
  HeartRateSource source, {
  required DateTime now,
  HeartRatePrimary primary = HeartRatePrimary.strap,
  HeartReading? strap,
  HeartReading? watch,
}) {
  bool fresh(HeartReading? r) =>
      r != null && now.difference(r.at) < heartReadingFresh;
  final hasStrap = fresh(strap);
  final hasWatch = fresh(watch);
  HeartSourceUse only(HeartDevice device, bool has) =>
      (device: has ? device : null, isFallback: false);
  return switch (source) {
    HeartRateSource.none => (device: null, isFallback: false),
    HeartRateSource.strap => only(HeartDevice.strap, hasStrap),
    HeartRateSource.watch => only(HeartDevice.watch, hasWatch),
    HeartRateSource.automatic => switch (primary) {
      HeartRatePrimary.strap when hasStrap => (
        device: HeartDevice.strap,
        isFallback: false,
      ),
      HeartRatePrimary.watch when hasWatch => (
        device: HeartDevice.watch,
        isFallback: false,
      ),
      HeartRatePrimary.strap => (
        device: hasWatch ? HeartDevice.watch : null,
        isFallback: hasWatch,
      ),
      HeartRatePrimary.watch => (
        device: hasStrap ? HeartDevice.strap : null,
        isFallback: hasStrap,
      ),
    },
  };
}

/// The reading to show and count under [source] and [primary]
/// ([heartSourceUse]); `null` without a fresh one.
HeartReading? chooseHeartRate(
  HeartRateSource source, {
  required DateTime now,
  HeartRatePrimary primary = HeartRatePrimary.strap,
  HeartReading? strap,
  HeartReading? watch,
}) {
  final use = heartSourceUse(
    source,
    now: now,
    primary: primary,
    strap: strap,
    watch: watch,
  );
  return switch (use.device) {
    HeartDevice.strap => strap,
    HeartDevice.watch => watch,
    null => null,
  };
}

/// Whether the phone should forward its strap to the watch: a watch
/// workout runs and the strap is a source the setting allows. With the
/// watch preferred ([HeartRatePrimary.watch]) the watch still gets it, to
/// stand in when its own sensor drops out.
bool forwardsStrapToWatch(HeartRateSource source) =>
    source == HeartRateSource.automatic || source == HeartRateSource.strap;

/// The primary heart-rate source the settings pick, as the picker shows
/// it: a single source is itself, Automatic (and None) its preference.
HeartRatePrimary shownPrimary(AppPrefs prefs) =>
    switch (prefs.heartRateSource) {
      HeartRateSource.watch => HeartRatePrimary.watch,
      HeartRateSource.strap => HeartRatePrimary.strap,
      HeartRateSource.automatic ||
      HeartRateSource.none => prefs.heartRatePrimary,
    };
