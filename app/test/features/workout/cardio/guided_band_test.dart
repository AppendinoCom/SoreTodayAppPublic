import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soretoday/app/theme.dart';
import 'package:soretoday/domain/cardio/cardio_modality.dart';
import 'package:soretoday/domain/cardio/guided_session.dart';
import 'package:soretoday/domain/cardio/heart_zones.dart';
import 'package:soretoday/domain/cardio/segment_clock.dart';
import 'package:soretoday/domain/cardio/target_range.dart';
import 'package:soretoday/features/workout/cardio/guided_band.dart';
import 'package:soretoday/features/workout/cardio/guided_cues.dart';
import 'package:soretoday/l10n/app_localizations_delegates.dart';
import 'package:soretoday/l10n/generated/app_localizations.dart';

final _zones = HeartZones([118, 136, 154, 172]);
final _start = DateTime(2026, 12, 10, 18);

/// Fat burn, 15 minutes: 3 warm-up, 10 steady in zone 2, 2 cool-down.
SegmentClock _clock() => SegmentClock(
  buildGuidedSession(
    GuidedIntent.fatBurn,
    CardioModality.outdoorRun,
    minutes: 15,
  ).segments,
).start(_start);

Future<void> _pump(WidgetTester tester, GuidedNow now) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: appTheme(Brightness.light),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: GuidedBand(
          segment: now.segment,
          range: now.range,
          left: now.left,
          position: now.position,
        ),
      ),
    ),
  );
}

String? _text(WidgetTester tester, String key) {
  final found = find.byKey(Key(key));
  return found.evaluate().isEmpty ? null : tester.widget<Text>(found).data;
}

void main() {
  test('a plain session has no guided state', () {
    expect(guidedNowOf(null, _start, bpm: 120, zones: _zones), isNull);
  });

  testWidgets('an open range reads on its own', (tester) async {
    final now = guidedNowOf(
      _clock(),
      _start.add(const Duration(minutes: 1)),
      bpm: 100,
      zones: _zones,
    )!;
    await _pump(tester, now);
    expect(_text(tester, 'guided_range'), 'Up to 135 bpm');
    expect(_text(tester, 'guided_status'), 'In range');
  });

  testWidgets('in, below and above the range, and without a heart rate', (
    tester,
  ) async {
    final clock = _clock();
    final at = _start.add(const Duration(minutes: 5));
    final cases = {
      125: 'In range',
      100: 'Below range: pick it up',
      150: 'Above range: ease off',
      null: 'No heart rate yet',
    };
    for (final MapEntry(key: bpm, value: status) in cases.entries) {
      final now = guidedNowOf(clock, at, bpm: bpm, zones: _zones)!;
      await _pump(tester, now);
      expect(_text(tester, 'guided_range'), 'Stay in 118–135 bpm');
      expect(_text(tester, 'guided_left'), '8:00 left');
      expect(_text(tester, 'guided_status'), status, reason: '$bpm bpm');
    }
  });

  testWidgets('without zones the range is said in words, with no status', (
    tester,
  ) async {
    final now = guidedNowOf(
      _clock(),
      _start.add(const Duration(minutes: 1)),
      bpm: 150,
      zones: null,
    )!;
    expect(now.range, isA<WordedRange>());
    await _pump(tester, now);
    expect(_text(tester, 'guided_range'), 'You can speak in full sentences');
    expect(_text(tester, 'guided_left'), '2:00 left');
    expect(_text(tester, 'guided_status'), isNull);
  });
}
