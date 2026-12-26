import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/heart_rate/heart_rate_choice.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';

void main() {
  final now = DateTime(2026, 12, 12, 18);
  final strap = (bpm: 150, source: 'Polar H10', at: now);
  final watch = (bpm: 140, source: 'Apple Watch', at: now);
  final old = now.subtract(const Duration(seconds: 11));
  final staleStrap = (bpm: 150, source: 'Polar H10', at: old);
  final staleWatch = (bpm: 140, source: 'Apple Watch', at: old);

  HeartSourceUse use(
    HeartRatePrimary primary, {
    HeartReading? s,
    HeartReading? w,
    HeartRateSource source = HeartRateSource.automatic,
  }) => heartSourceUse(source, now: now, primary: primary, strap: s, watch: w);

  test('the chosen primary is used while both send', () {
    expect(use(HeartRatePrimary.watch, s: strap, w: watch), (
      device: HeartDevice.watch,
      isFallback: false,
    ));
    expect(use(HeartRatePrimary.strap, s: strap, w: watch), (
      device: HeartDevice.strap,
      isFallback: false,
    ));
  });

  test('falls back to the other while the primary is silent', () {
    expect(use(HeartRatePrimary.watch, s: strap, w: staleWatch), (
      device: HeartDevice.strap,
      isFallback: true,
    ));
    expect(use(HeartRatePrimary.strap, s: staleStrap, w: watch), (
      device: HeartDevice.watch,
      isFallback: true,
    ));
  });

  test('nothing fresh is nothing in use', () {
    expect(use(HeartRatePrimary.watch, s: staleStrap, w: staleWatch), (
      device: null,
      isFallback: false,
    ));
  });

  test('a single source never falls back', () {
    expect(
      use(
        HeartRatePrimary.strap,
        s: staleStrap,
        w: watch,
        source: HeartRateSource.strap,
      ).device,
      isNull,
    );
    expect(
      use(HeartRatePrimary.strap, w: watch, source: HeartRateSource.none),
      (device: null, isFallback: false),
    );
  });

  test('chooseHeartRate follows the primary', () {
    expect(
      chooseHeartRate(
        HeartRateSource.automatic,
        now: now,
        primary: HeartRatePrimary.watch,
        strap: strap,
        watch: watch,
      ),
      watch,
    );
  });

  test('the primary is remembered in the settings', () {
    final prefs = const AppPrefs().withChanges({
      AppPrefs.keyHeartRatePrimary: 'watch',
      AppPrefs.keyPhaseHaptics: false,
    });
    expect(prefs.heartRatePrimary, HeartRatePrimary.watch);
    expect(prefs.phaseHaptics, isFalse);
    expect(prefs.phaseCues, isTrue);
    expect(const AppPrefs().heartRatePrimary, HeartRatePrimary.strap);
  });
}
