import 'dart:convert';

/// A short id that is the same every time for the same [text]: 16 hex
/// digits of two FNV-1a hashes of its UTF-8 bytes. Importing a file again
/// gives its workouts and exercises the ids they had the first time.
String stableIdOf(String text) {
  final bytes = utf8.encode(text);
  return _fnv1a(bytes, 0x811c9dc5) + _fnv1a(bytes.reversed, 0x050c5d1f);
}

String _fnv1a(Iterable<int> bytes, int offset) {
  var hash = offset;
  for (final byte in bytes) {
    hash = ((hash ^ byte) * 0x01000193) & 0xFFFFFFFF;
  }
  return hash.toRadixString(16).padLeft(8, '0');
}
