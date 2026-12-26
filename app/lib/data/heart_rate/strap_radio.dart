import 'package:universal_ble/universal_ble.dart';

/// The phone's Bluetooth radio as a strap scan uses it, so the scan can be
/// tested without one.
abstract class StrapRadio {
  /// Devices heard advertising while a scan runs.
  Stream<BleDevice> get adverts;

  Future<void> requestPermissions();

  /// Starts listening for devices that advertise [service].
  Future<void> startScan(String service);

  Future<void> stopScan();

  /// Devices with [service] that are already connected to the phone, by
  /// the system or another app. A strap connected like that stops
  /// advertising, so a scan alone never finds it.
  Future<List<BleDevice>> connected(String service);
}

/// [StrapRadio] over `universal_ble` (BSD-3-Clause).
class UniversalStrapRadio implements StrapRadio {
  const UniversalStrapRadio();

  @override
  Stream<BleDevice> get adverts => UniversalBle.scanStream;

  @override
  Future<void> requestPermissions() => UniversalBle.requestPermissions();

  @override
  Future<void> startScan(String service) =>
      UniversalBle.startScan(scanFilter: ScanFilter(withServices: [service]));

  @override
  Future<void> stopScan() => UniversalBle.stopScan();

  @override
  Future<List<BleDevice>> connected(String service) =>
      UniversalBle.getSystemDevices(
        withServices: [service],
        timeout: const Duration(seconds: 5),
      );
}
