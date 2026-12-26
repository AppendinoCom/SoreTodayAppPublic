/// A day's name without the day number it starts with, when that number
/// is [day]: `Day 2: Upper` → `Upper`, `Day 2 - Upper` → `Upper`, `Day 2`
/// → `` (nothing is left). Any other name stays as it is (`Upper A`,
/// `Day 3: Legs` on day 2), so a title that adds `Day 2` itself says the
/// day once.
String nameAfterDayNumber(String name, int day) {
  final match = _leadingDay.firstMatch(name);
  if (match == null || int.parse(match.group(1)!) != day) return name;
  return name.substring(match.end).trim();
}

/// `Day 2`, `day 02`, `D2` and what separates it from the rest
/// (`:`, `·`, `-`, `–`, `—`, `.`, `,` or a space).
final _leadingDay = RegExp(
  r'^\s*(?:day|d)\s*0*(\d+)\b\s*[:·\-–—.,]?\s*',
  caseSensitive: false,
);
