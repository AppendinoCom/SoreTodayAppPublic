/// Whether [version] of a program is newer than [than]. Versions are dates
/// (`2026-12-22`) or numbers (`1.10`): their numbers are compared from the
/// left. A program without a version is older than one with one.
bool isNewerVersion(String? version, {required String? than}) {
  final mine = _numbersOf(version), other = _numbersOf(than);
  for (var i = 0; i < mine.length; i++) {
    if (i >= other.length) return true;
    if (mine[i] != other[i]) return mine[i] > other[i];
  }
  return false;
}

List<int> _numbersOf(String? version) => [
  for (final match in RegExp(r'\d+').allMatches(version ?? ''))
    int.parse(match.group(0)!),
];
