/// What an ICU message of an ARB file is made of, for the tests that
/// compare a translation with the English text.
class IcuMessage {
  IcuMessage._(this._text) {
    _read(0);
  }

  /// Throws a [FormatException] on braces or branches that do not add up.
  factory IcuMessage.parse(String text) => IcuMessage._(text);

  final String _text;

  /// The names of all placeholders.
  final names = <String>{};

  /// The branches of every `plural` (`one`, `=0`) by its placeholder.
  final plurals = <(String, Set<String>)>[];

  /// The branches of every `select` by its placeholder.
  final selects = <(String, Set<String>)>[];

  static final _open = RegExp(r'\{\s*(\w+)\s*(?:\}|,\s*(plural|select)\s*,)');
  static final _branch = RegExp(r'\s*(=\d+|\w+)\s*\{');
  static final _close = RegExp(r'\s*\}');

  /// Reads from [at] to the end, or past the brace that closes a branch.
  int _read(int at, {bool isBranch = false}) {
    while (at < _text.length) {
      switch (_text[at]) {
        case '{':
          at = _placeholder(at);
        case '}' when isBranch:
          return at + 1;
        case '}':
          throw FormatException('A } too many', _text, at);
        default:
          at++;
      }
    }
    if (isBranch) throw FormatException('A } is missing', _text);
    return at;
  }

  int _placeholder(int start) {
    final open = _open.matchAsPrefix(_text, start);
    if (open == null) throw FormatException('No placeholder', _text, start);
    names.add(open[1]!);
    final kind = open[2];
    if (kind == null) return open.end;
    final branches = <String>{};
    var at = open.end;
    while (true) {
      final branch = _branch.matchAsPrefix(_text, at);
      if (branch == null) break;
      branches.add(branch[1]!);
      at = _read(branch.end, isBranch: true);
    }
    (kind == 'plural' ? plurals : selects).add((open[1]!, branches));
    final close = _close.matchAsPrefix(_text, at);
    if (close == null) throw FormatException('No end of $kind', _text, at);
    return close.end;
  }
}
