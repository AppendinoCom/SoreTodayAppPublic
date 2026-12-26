import 'package:flutter/widgets.dart' show Locale;

import '../../domain/settings/distance_unit.dart';
import '../../domain/settings/weight_unit.dart';
import '../../l10n/generated/app_localizations.dart';

/// A weight unit as [locale] writes it: `kg`, `кг`.
extension WeightUnitText on WeightUnit {
  String shownIn(String locale) {
    final l10n = lookupAppLocalizations(Locale(locale));
    return switch (this) {
      WeightUnit.kg => l10n.unitKg,
      WeightUnit.lb => l10n.unitLb,
    };
  }
}

/// A distance unit as [locale] writes it: `km`, `км`.
extension DistanceUnitText on DistanceUnit {
  String shownIn(String locale) {
    final l10n = lookupAppLocalizations(Locale(locale));
    return switch (this) {
      DistanceUnit.km => l10n.unitKm,
      DistanceUnit.mi => l10n.unitMi,
    };
  }
}
