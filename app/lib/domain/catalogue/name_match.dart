/// Whether [name] has every word of [query] in it, whatever the case and
/// the shape of the apostrophes; an empty query is in no name.
bool nameMatches(String name, String query) {
  final words = _plain(query).split(' ').where((word) => word.isNotEmpty);
  final text = _plain(name);
  return words.isNotEmpty && words.every(text.contains);
}

String _plain(String text) => text
    .toLowerCase()
    .replaceAll(RegExp('[‘’]'), "'")
    .replaceAll(RegExp(r'\s+'), ' ');
