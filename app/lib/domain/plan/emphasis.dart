/// A piece of a text and whether the program's author emphasised it.
typedef TextPiece = ({String text, bool isStrong});

/// Splits a program text at its `**strong**` marks, the only markup the
/// program files use. A mark without its pair stays as it is written.
List<TextPiece> splitEmphasis(String text) {
  const mark = '**';
  final pieces = <TextPiece>[];
  var start = 0;
  while (true) {
    final open = text.indexOf(mark, start);
    final close = open < 0 ? -1 : text.indexOf(mark, open + mark.length);
    if (close < 0) break;
    if (open > start) {
      pieces.add((text: text.substring(start, open), isStrong: false));
    }
    final strong = text.substring(open + mark.length, close);
    if (strong.isNotEmpty) pieces.add((text: strong, isStrong: true));
    start = close + mark.length;
  }
  if (start < text.length) {
    pieces.add((text: text.substring(start), isStrong: false));
  }
  return pieces;
}
