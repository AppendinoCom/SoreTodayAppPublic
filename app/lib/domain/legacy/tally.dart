import 'dart:convert';

/// Counts values and names the most frequent one; ties go to the first seen.
class Tally<T> {
  final _counts = <String, int>{};
  final _values = <String, T>{};

  void add(T value) {
    final key = jsonEncode(value);
    _counts[key] = (_counts[key] ?? 0) + 1;
    _values.putIfAbsent(key, () => value);
  }

  int get distinct => _counts.length;

  T? get top {
    String? best;
    for (final entry in _counts.entries) {
      if (best == null || entry.value > _counts[best]!) best = entry.key;
    }
    return best == null ? null : _values[best];
  }
}

/// Lower-case identifier made of the letters and digits of [text].
String slugify(String text) {
  final slug = text
      .toLowerCase()
      .replaceAll(RegExp('[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
  return slug.isEmpty ? 'item' : slug;
}

/// Hands out a unique slug per distinct name.
class SlugRegistry {
  final _byName = <String, String>{};
  final _taken = <String>{};

  /// Registers a name that already has an id.
  void seed(String name, String id) {
    _byName[name] = id;
    _taken.add(id);
  }

  String idOf(String name) => _byName.putIfAbsent(name, () {
    final base = slugify(name);
    var candidate = base;
    for (var n = 2; !_taken.add(candidate); n++) {
      candidate = '$base-$n';
    }
    return candidate;
  });
}
