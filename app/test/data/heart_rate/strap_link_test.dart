import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/data/heart_rate/strap_link.dart';
import 'package:soretoday/data/heart_rate/strap_radio.dart';
import 'package:universal_ble/universal_ble.dart';

/// A radio in the test's hands: what is already connected to the phone and
/// what advertises once the scan starts.
class _FakeRadio implements StrapRadio {
  _FakeRadio({this.alreadyConnected = const [], this.connectedFails = false});

  final List<BleDevice> alreadyConnected;
  final bool connectedFails;
  final _adverts = StreamController<BleDevice>.broadcast();
  String? scannedFor;

  void advertise(BleDevice device) => _adverts.add(device);

  @override
  Stream<BleDevice> get adverts => _adverts.stream;

  @override
  Future<void> requestPermissions() async {}

  @override
  Future<void> startScan(String service) async => scannedFor = service;

  @override
  Future<void> stopScan() async {}

  @override
  Future<List<BleDevice>> connected(String service) async {
    if (connectedFails) throw StateError('not supported');
    return alreadyConnected;
  }
}

Future<List<StrapFound>> _lastFound(
  Stream<List<StrapFound>> scan, {
  void Function()? whileScanning,
}) async {
  var last = <StrapFound>[];
  final done = Completer<void>();
  final sub = scan.listen((found) => last = found, onDone: done.complete);
  await pumpEventQueue();
  whileScanning?.call();
  await pumpEventQueue();
  await sub.cancel();
  return last;
}

void main() {
  test('lists a strap already connected to the phone, which no longer '
      'advertises', () async {
    // The Polar was connected in the phone's Bluetooth settings: a scan
    // alone never hears it.
    final radio = _FakeRadio(
      alreadyConnected: [BleDevice(deviceId: 'h10', name: 'Polar H10 A1B2')],
    );
    final found = await _lastFound(BleStrapLink(radio).scan());
    expect(found.map((s) => (s.id, s.name)), [('h10', 'Polar H10 A1B2')]);
    expect(radio.scannedFor, '0000180d-0000-1000-8000-00805f9b34fb');
  });

  test('a connected strap without a name still shows', () async {
    final radio = _FakeRadio(
      alreadyConnected: [BleDevice(deviceId: 'x', name: '')],
    );
    final found = await _lastFound(BleStrapLink(radio).scan());
    expect(found.single.name, BleStrapLink.unnamedStrap);
  });

  test('keeps scanning when the phone cannot list connected straps', () async {
    final radio = _FakeRadio(connectedFails: true);
    final found = await _lastFound(
      BleStrapLink(radio).scan(),
      whileScanning: () => radio.advertise(
        BleDevice(deviceId: 'tickr', name: 'TICKR', rssi: -60),
      ),
    );
    expect(found.map((s) => (s.id, s.rssi)), [('tickr', -60)]);
  });

  test('a connected strap heard advertising too is listed once, with its '
      'signal', () async {
    final radio = _FakeRadio(
      alreadyConnected: [BleDevice(deviceId: 'h10', name: 'Polar H10')],
    );
    final found = await _lastFound(
      BleStrapLink(radio).scan(),
      whileScanning: () => radio.advertise(
        BleDevice(deviceId: 'h10', name: 'Polar H10', rssi: -50),
      ),
    );
    expect(found.map((s) => (s.id, s.rssi)), [('h10', -50)]);
  });
}
