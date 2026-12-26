/// How this app writes a CSV file: RFC 4180 with CRLF line ends, UTF-8
/// with a byte order mark (so spreadsheet apps read accents right), ISO
/// dates and a `.` before decimals whatever the phone's language.
library;

/// Put at the start of every file; `CsvTable.parse` skips it.
const csvByteOrderMark = '\uFEFF';

/// Ends every record, header included.
const csvLineEnd = '\r\n';

final _needsQuotes = RegExp('[",\r\n]');

/// [value] as one CSV field: quoted when it holds a comma, a quote or a
/// line break, with its quotes doubled. Leading and trailing spaces are
/// quoted too, so a reader that trims cells keeps them apart from text.
String csvField(String value) {
  final spaced =
      value.isNotEmpty && (value.startsWith(' ') || value.endsWith(' '));
  if (!spaced && !_needsQuotes.hasMatch(value)) return value;
  return '"${value.replaceAll('"', '""')}"';
}

/// Writes [fields] as one record, with its line end, into [out].
void writeCsvRecord(StringBuffer out, List<String> fields) {
  for (var i = 0; i < fields.length; i++) {
    if (i > 0) out.write(',');
    out.write(csvField(fields[i]));
  }
  out.write(csvLineEnd);
}

/// [value] with at most [decimals] decimals and no trailing zeros: `82.5`,
/// `100`, `0.125`. Empty for `null`.
String csvNumber(num? value, {int decimals = 3}) {
  if (value == null || !value.isFinite) return '';
  if (value is int) return '$value';
  final fixed = value.toStringAsFixed(decimals);
  if (!fixed.contains('.')) return fixed;
  final trimmed = fixed.replaceFirst(RegExp(r'\.?0+$'), '');
  return trimmed == '-0' ? '0' : trimmed;
}

/// [moment] on the phone's clock as `2026-03-07 18:20:05`, which every
/// spreadsheet app reads as a date and time. Empty for `null`.
String csvMoment(DateTime? moment) {
  if (moment == null) return '';
  final local = moment.toLocal();
  return '${csvDay(local)} ${_two(local.hour)}:${_two(local.minute)}:'
      '${_two(local.second)}';
}

/// The date of [moment] as `2026-03-07`, as it stands (no zone change).
String csvDay(DateTime moment) =>
    '${moment.year.toString().padLeft(4, '0')}-${_two(moment.month)}-'
    '${_two(moment.day)}';

String _two(int value) => value.toString().padLeft(2, '0');
