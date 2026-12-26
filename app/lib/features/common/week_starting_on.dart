import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Lets the calendars under [child] (a date picker) begin the week on
/// [firstWeekday], as `DateTime` numbers it (1 Monday … 7 Sunday), not on
/// the day the phone's language would choose.
class WeekStartingOn extends StatelessWidget {
  const WeekStartingOn(this.firstWeekday, {required this.child, super.key});

  final int firstWeekday;
  final Widget child;

  @override
  Widget build(BuildContext context) => Localizations.override(
    context: context,
    delegates: [_Delegate(firstWeekday % 7)],
    child: child,
  );
}

class _Delegate extends LocalizationsDelegate<MaterialLocalizations> {
  const _Delegate(this.firstDayIndex);

  /// Sunday 0 … Saturday 6, as MaterialLocalizations numbers it.
  final int firstDayIndex;

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<MaterialLocalizations> load(Locale locale) =>
      SynchronousFuture(_WeekLocalizations(firstDayIndex));

  @override
  bool shouldReload(_Delegate old) => old.firstDayIndex != firstDayIndex;
}

class _WeekLocalizations extends DefaultMaterialLocalizations {
  const _WeekLocalizations(this._firstDayIndex);

  final int _firstDayIndex;

  @override
  int get firstDayOfWeekIndex => _firstDayIndex;
}
