import 'dart:typed_data';

import 'gps_route.dart';

/// A route as compact bytes: each value is stored as the difference to
/// the one before it, as a zig-zag varint. Latitude and longitude to a
/// millionth of a degree (about 11 cm), metres, seconds and altitude to a
/// tenth; the time of each fix to a tenth of a second. A point of a run
/// takes about 10 bytes: an hour's run with a point every 3 m some 35 KB,
/// a quarter of what JSON would.
///
/// Layout: version, the first fix's time (epoch milliseconds), section
/// count, then per section its point count and its points (lat, lon,
/// metres, moving seconds, time, altitude; the altitude's lowest bit says
/// whether it is there).
abstract final class RouteCodec {
  static const version = 1;

  static Uint8List encode(GpsRoute route) {
    final out = BytesBuilder(copy: false);
    _write(out, version);
    final points = route.points;
    final start = points.isEmpty ? 0 : points.first.time.millisecondsSinceEpoch;
    _write(out, start);
    _write(out, route.sections.length);
    var last = const _Fixed(0, 0, 0, 0, 0, 0);
    for (final section in route.sections) {
      _write(out, section.length);
      for (final point in section) {
        final fixed = _Fixed.of(point, start);
        _write(out, _zig(fixed.lat - last.lat));
        _write(out, _zig(fixed.lon - last.lon));
        _write(out, _zig(fixed.meters - last.meters));
        _write(out, _zig(fixed.seconds - last.seconds));
        _write(out, _zig(fixed.time - last.time));
        final altitude = point.altitude == null
            ? 0
            : _zig(fixed.altitude - last.altitude) << 1 | 1;
        _write(out, altitude);
        last = point.altitude == null
            ? fixed.withAltitude(last.altitude)
            : fixed;
      }
    }
    return out.takeBytes();
  }

  /// Throws a [FormatException] for bytes that are not a route.
  static GpsRoute decode(List<int> bytes) {
    final reader = _Reader(bytes);
    if (reader.next() != version) {
      throw const FormatException('Unknown route version');
    }
    final start = reader.next();
    final sections = <List<TrackPoint>>[];
    var lat = 0, lon = 0, meters = 0, seconds = 0, time = 0, altitude = 0;
    for (var s = reader.next(); s > 0; s--) {
      final points = <TrackPoint>[];
      for (var n = reader.next(); n > 0; n--) {
        lat += _unzig(reader.next());
        lon += _unzig(reader.next());
        meters += _unzig(reader.next());
        seconds += _unzig(reader.next());
        time += _unzig(reader.next());
        final alt = reader.next();
        if (alt & 1 == 1) altitude += _unzig(alt >> 1);
        points.add(
          TrackPoint(
            latitude: lat / 1e6,
            longitude: lon / 1e6,
            meters: meters / 10,
            seconds: seconds / 10,
            time: DateTime.fromMillisecondsSinceEpoch(
              start + time * 100,
              isUtc: true,
            ),
            altitude: alt & 1 == 1 ? altitude / 10 : null,
          ),
        );
      }
      sections.add(points);
    }
    return GpsRoute(sections);
  }

  static void _write(BytesBuilder out, int value) {
    var v = value;
    while (v >= 0x80) {
      out.addByte((v & 0x7f) | 0x80);
      v >>= 7;
    }
    out.addByte(v);
  }

  static int _zig(int v) => v >= 0 ? v << 1 : ((-v) << 1) - 1;
  static int _unzig(int v) => v.isEven ? v >> 1 : -((v + 1) >> 1);
}

class _Fixed {
  const _Fixed(
    this.lat,
    this.lon,
    this.meters,
    this.seconds,
    this.time,
    this.altitude,
  );

  factory _Fixed.of(TrackPoint p, int start) => _Fixed(
    (p.latitude * 1e6).round(),
    (p.longitude * 1e6).round(),
    (p.meters * 10).round(),
    (p.seconds * 10).round(),
    ((p.time.millisecondsSinceEpoch - start) / 100).round(),
    ((p.altitude ?? 0) * 10).round(),
  );

  final int lat, lon, meters, seconds, time, altitude;

  _Fixed withAltitude(int value) =>
      _Fixed(lat, lon, meters, seconds, time, value);
}

class _Reader {
  _Reader(this._bytes);

  final List<int> _bytes;
  var _at = 0;

  int next() {
    var value = 0;
    var shift = 0;
    while (true) {
      if (_at >= _bytes.length) {
        throw const FormatException('Route bytes end too soon');
      }
      final byte = _bytes[_at++];
      value |= (byte & 0x7f) << shift;
      if (byte & 0x80 == 0) return value;
      shift += 7;
      if (shift > 56) throw const FormatException('Route value too long');
    }
  }
}
