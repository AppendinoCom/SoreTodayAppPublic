import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/heart_rate/strap_link.dart';
import 'package:soretoday/data/prefs_provider.dart';
import 'package:soretoday/data/providers.dart';
import 'package:soretoday/data/settings_repository.dart';
import 'package:soretoday/domain/cardio/heart_zones.dart';
import 'package:soretoday/domain/heart_rate/heart_rate_measurement.dart';
import 'package:soretoday/domain/settings/app_prefs.dart';
import 'package:soretoday/features/heart_rate/strap_provider.dart';
import 'package:soretoday/features/settings/heart_zones_provider.dart';

import '../../support/test_database.dart';

class _Strap implements StrapLink {
  final events = StreamController<StrapEvent>.broadcast();
  int connects = 0;

  @override
  Stream<StrapEvent> connect(String id) {
    connects++;
    return events.stream;
  }

  @override
  Stream<List<StrapFound>> scan({
    Duration time = const Duration(seconds: 15),
  }) => const Stream.empty();
}

/// The zones as Health answers: none at first, then the lifter's.
class _Zones extends Notifier<HeartZones?> {
  @override
  HeartZones? build() => null;

  void answer(HeartZones zones) => state = zones;
}

final _zones = NotifierProvider<_Zones, HeartZones?>(_Zones.new);

void main() {
  late _Strap strap;
  late ProviderContainer container;
  late DateTime now;

  setUp(() async {
    final db = testDatabase();
    addTearDown(db.close);
    final settings = SettingsRepository(db);
    await settings.put(AppPrefs.keyStrapId, 'h10');
    await settings.put(AppPrefs.keyStrapName, 'Polar H10');
    strap = _Strap();
    now = DateTime.utc(2026, 12, 27, 12);
    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(() => now),
        strapLinkProvider.overrideWithValue(strap),
        heartZonesProvider.overrideWith((ref) => ref.watch(_zones)),
      ],
    );
    addTearDown(container.dispose);
    await container.read(prefsProvider.future);
    container.listen(strapProvider, (_, _) {});
    await pumpEventQueue();
  });

  Future<void> beat(int bpm) async {
    strap.events.add(StrapBeat(HeartRateMeasurement(bpm: bpm)));
    await pumpEventQueue();
  }

  test('zones that arrive later do not drop the strap, and count', () async {
    expect(strap.connects, 1);
    await beat(130);
    container
        .read(_zones.notifier)
        .answer(HeartZones.parse('120,140,155,170')!);
    await pumpEventQueue();
    expect(strap.connects, 1, reason: 'one link through the whole workout');
    expect(container.read(strapProvider).reading?.bpm, 130);
    now = now.add(const Duration(seconds: 4));
    await beat(131);
    final tally = container.read(strapProvider.notifier).takeTally();
    expect(tally?.zoneSeconds, [0, 4, 0, 0, 0]);
  });

  test('0 from a strap that lost the skin is no heart rate', () async {
    await beat(92);
    await beat(0);
    expect(container.read(strapProvider).reading?.bpm, 92);
  });
}
