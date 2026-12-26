import 'dart:async';
import 'dart:typed_data';

import 'package:universal_ble/universal_ble.dart';

import '../../domain/heart_rate/heart_rate_measurement.dart';
import 'strap_radio.dart';

/// A strap found by a scan.
typedef StrapFound = ({String id, String name, int? rssi});

/// What a connected strap reports.
sealed class StrapEvent {
  const StrapEvent();
}

class StrapConnected extends StrapEvent {
  const StrapConnected();
}

class StrapDisconnected extends StrapEvent {
  const StrapDisconnected();
}

class StrapBattery extends StrapEvent {
  const StrapBattery(this.percent);
  final int percent;
}

class StrapBeat extends StrapEvent {
  const StrapBeat(this.measurement);
  final HeartRateMeasurement measurement;
}

/// Any Bluetooth strap or armband with the standard heart-rate profile
/// (service `0x180D`, measurement `0x2A37`, battery `0x180F`/`0x2A19`):
/// Polar H10, Garmin HRM, Wahoo TICKR and most gym straps.
abstract class StrapLink {
  /// Nearby straps, the list growing as more answer, for [time].
  Stream<List<StrapFound>> scan({Duration time = const Duration(seconds: 15)});

  /// Connects to [id] and keeps reconnecting while listened to.
  Stream<StrapEvent> connect(String id);
}

/// [StrapLink] over `universal_ble` (BSD-3-Clause).
class BleStrapLink implements StrapLink {
  BleStrapLink([this._radio = const UniversalStrapRadio()]);

  final StrapRadio _radio;

  static const _heartRate = '0000180d-0000-1000-8000-00805f9b34fb';
  static const _measurement = '00002a37-0000-1000-8000-00805f9b34fb';
  static const _batteryService = '0000180f-0000-1000-8000-00805f9b34fb';
  static const _batteryLevel = '00002a19-0000-1000-8000-00805f9b34fb';
  static const _retry = Duration(seconds: 5);

  /// The name of a connected strap that does not tell its own.
  static const unnamedStrap = 'Heart rate strap';

  @override
  Stream<List<StrapFound>> scan({Duration time = const Duration(seconds: 15)}) {
    final found = <String, StrapFound>{};
    late final StreamController<List<StrapFound>> out;
    StreamSubscription<BleDevice>? results;
    Timer? stop;
    Future<void> finish() async {
      stop?.cancel();
      await results?.cancel();
      await _radio.stopScan().catchError((_) {});
      if (!out.isClosed) await out.close();
    }

    void add(BleDevice device, {String? fallbackName}) {
      final name = (device.name?.isNotEmpty ?? false)
          ? device.name!
          : fallbackName;
      if (name == null || out.isClosed) return;
      found[device.deviceId] = (
        id: device.deviceId,
        name: name,
        rssi: device.rssi ?? found[device.deviceId]?.rssi,
      );
      out.add(found.values.toList());
    }

    out = StreamController<List<StrapFound>>(
      onListen: () async {
        results = _radio.adverts.listen(add);
        stop = Timer(time, finish);
        try {
          await _radio.requestPermissions();
          for (final device in await _connected()) {
            add(device, fallbackName: unnamedStrap);
          }
          await _radio.startScan(_heartRate);
        } on Object catch (error) {
          if (!out.isClosed) out.addError(error);
          await finish();
        }
      },
      onCancel: finish,
    );
    return out.stream;
  }

  /// Straps already connected to the phone; none when the phone can't say.
  Future<List<BleDevice>> _connected() async {
    try {
      return await _radio.connected(_heartRate);
    } on Object {
      return const [];
    }
  }

  @override
  Stream<StrapEvent> connect(String id) {
    late final StreamController<StrapEvent> out;
    final subscriptions = <StreamSubscription<Object>>[];
    Timer? retry;
    var closed = false;

    Future<void> attempt() async {
      if (closed) return;
      try {
        await UniversalBle.connect(id, timeout: const Duration(seconds: 20));
        await UniversalBle.discoverServices(id);
        await UniversalBle.subscribeNotifications(id, _heartRate, _measurement);
        if (closed) return;
        out.add(const StrapConnected());
        final battery = await UniversalBle.read(
          id,
          _batteryService,
          _batteryLevel,
        ).catchError((_) => Uint8List(0));
        if (battery.isNotEmpty && !closed) out.add(StrapBattery(battery[0]));
      } on Object {
        if (!closed) retry = Timer(_retry, attempt);
      }
    }

    out = StreamController<StrapEvent>(
      onListen: () {
        subscriptions
          ..add(
            UniversalBle.characteristicValueStream(id, _measurement).listen((
              bytes,
            ) {
              final beat = HeartRateMeasurement.parse(bytes);
              if (beat != null) out.add(StrapBeat(beat));
            }),
          )
          ..add(
            UniversalBle.connectionStream(id).listen((connected) {
              if (connected || closed) return;
              out.add(const StrapDisconnected());
              retry?.cancel();
              retry = Timer(_retry, attempt);
            }),
          );
        attempt();
      },
      onCancel: () async {
        closed = true;
        retry?.cancel();
        for (final s in subscriptions) {
          await s.cancel();
        }
        await UniversalBle.disconnect(id).catchError((_) {});
      },
    );
    return out.stream;
  }
}
