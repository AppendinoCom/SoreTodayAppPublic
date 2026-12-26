const _accented = 'áäàâãåčćçďéěèêëíìîïľĺłňńñóôöòõøŕřšśťúůüùûýÿžźż';
const _plain = 'aaaaaacccdeeeeeiiiilllnnnoooooorrsstuuuuuyyzzz';

/// Lower case without accents and extra spaces, so that `drep` finds
/// `Drep`, `Zhyby` finds `zhyby` and `cviky` finds `Cviky`.
String foldText(String text) {
  final buffer = StringBuffer();
  for (final rune in text.toLowerCase().runes) {
    final char = String.fromCharCode(rune);
    final at = _accented.indexOf(char);
    buffer.write(at < 0 ? char : _plain[at]);
  }
  return buffer.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
}
