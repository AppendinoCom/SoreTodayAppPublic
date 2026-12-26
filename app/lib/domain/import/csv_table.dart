/// A CSV file read into a header and rows of cells.
///
/// Reads what spreadsheet apps write: quoted cells with commas, line
/// breaks and doubled quotes inside, a byte order mark, CRLF line ends,
/// and a semicolon instead of a comma where the first line uses one.
/// Lines with nothing in them are left out.
class CsvTable {
  CsvTable._(this.header, this.rows)
    : _columns = {
        for (final (index, name) in header.indexed) columnKey(name): index,
      };

  factory CsvTable.parse(String text) {
    final source = text.startsWith('\uFEFF') ? text.substring(1) : text;
    final lines = _records(source, _delimiterOf(source));
    if (lines.isEmpty) return CsvTable._(const [], const []);
    return CsvTable._([
      for (final name in lines.first) name.trim(),
    ], lines.skip(1).toList());
  }

  /// The column names as the file writes them.
  final List<String> header;
  final List<List<String>> rows;
  final Map<String, int> _columns;

  /// Whether the file has a column called [name], however it is written:
  /// `Exercise Name`, `exercise_name` and `EXERCISE NAME` are one column.
  bool has(String name) => _columns.containsKey(columnKey(name));

  /// The first of [names] the file has, or `null`.
  String? firstOf(List<String> names) {
    for (final name in names) {
      if (has(name)) return name;
    }
    return null;
  }

  /// The trimmed text of column [name] in [row]; empty when the file has
  /// no such column or the row is shorter.
  String cell(List<String> row, String name) {
    final index = _columns[columnKey(name)];
    if (index == null || index >= row.length) return '';
    return row[index].trim();
  }

  /// The text of column [name] in a file that writes text without quotes:
  /// its commas cut it into more cells than the header has, and those are
  /// put together again.
  String unquotedCell(List<String> row, String name) {
    final index = _columns[columnKey(name)];
    if (index == null) return '';
    final end = index + 1 + row.length - header.length;
    if (end <= index + 1) return cell(row, name);
    return row.sublist(index, end).join(',').trim();
  }
}

/// How a column name is compared: lower case, words only.
String columnKey(String name) =>
    name.toLowerCase().replaceAll(RegExp('[^a-z0-9]+'), ' ').trim();

/// A semicolon when the first line with anything in it has more of them
/// than commas outside quotes; a comma otherwise.
String _delimiterOf(String text) {
  var commas = 0, semicolons = 0;
  var quoted = false;
  for (var i = 0; i < text.length; i++) {
    final char = text[i];
    if (char == '"') quoted = !quoted;
    if (quoted) continue;
    if (char == '\n' || char == '\r') {
      if (commas + semicolons > 0) break;
      continue;
    }
    if (char == ',') commas++;
    if (char == ';') semicolons++;
  }
  return semicolons > commas ? ';' : ',';
}

List<List<String>> _records(String text, String delimiter) {
  final records = <List<String>>[];
  var record = <String>[];
  final field = StringBuffer();
  var quoted = false;
  void endField() {
    record.add(field.toString());
    field.clear();
  }

  void endRecord() {
    endField();
    if (record.any((cell) => cell.trim().isNotEmpty)) records.add(record);
    record = <String>[];
  }

  for (var i = 0; i < text.length; i++) {
    final char = text[i];
    if (quoted) {
      if (char != '"') {
        field.write(char);
      } else if (i + 1 < text.length && text[i + 1] == '"') {
        field.write('"');
        i++;
      } else {
        quoted = false;
      }
    } else if (char == '"') {
      quoted = true;
    } else if (char == delimiter) {
      endField();
    } else if (char == '\n' || char == '\r') {
      if (char == '\r' && i + 1 < text.length && text[i + 1] == '\n') i++;
      endRecord();
    } else {
      field.write(char);
    }
  }
  endRecord();
  return records;
}
