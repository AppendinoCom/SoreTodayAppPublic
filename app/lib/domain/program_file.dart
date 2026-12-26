import 'dart:convert';

import 'model/program.dart';

/// Text of a program file: JSON that keeps small objects (a set, a list of
/// ids) on one line, so a day reads like a table.
String encodeProgramFile(Program program) {
  final buffer = StringBuffer();
  _write(buffer, program.toJson(), 0);
  buffer.writeln();
  return buffer.toString();
}

Program decodeProgramFile(String text) =>
    Program.fromJson(jsonDecode(text) as Map<String, Object?>);

void _write(StringBuffer out, Object? value, int depth) {
  if (value is Map<String, Object?> && !_isFlat(value.values)) {
    _writeBlock(out, '{', '}', depth, [
      for (final entry in value.entries)
        () {
          out.write('${jsonEncode(entry.key)}: ');
          _write(out, entry.value, depth + 1);
        },
    ]);
  } else if (value is List<Object?> && !_isFlat(value)) {
    _writeBlock(out, '[', ']', depth, [
      for (final item in value) () => _write(out, item, depth + 1),
    ]);
  } else {
    out.write(_inline(value));
  }
}

void _writeBlock(
  StringBuffer out,
  String open,
  String close,
  int depth,
  List<void Function()> writers,
) {
  out.writeln(open);
  for (final (index, write) in writers.indexed) {
    out.write('  ' * (depth + 1));
    write();
    out.writeln(index == writers.length - 1 ? '' : ',');
  }
  out.write('${'  ' * depth}$close');
}

bool _isFlat(Iterable<Object?> values) =>
    values.every((value) => value is! Map && value is! List);

/// Single-line JSON with a space after `:` and `,`.
String _inline(Object? value) {
  if (value is Map<String, Object?>) {
    final fields = [
      for (final entry in value.entries)
        '${jsonEncode(entry.key)}: ${_inline(entry.value)}',
    ];
    return '{${fields.join(', ')}}';
  }
  if (value is List<Object?>) return '[${value.map(_inline).join(', ')}]';
  return jsonEncode(value);
}
