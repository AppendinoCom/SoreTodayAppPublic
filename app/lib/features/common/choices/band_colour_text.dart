import '../../../domain/gym/gym_bands.dart';
import '../../../l10n/generated/app_localizations.dart';

/// The colour of [band] in the lifter's language, `Band` for one that is
/// not on the palette.
String bandColourText(AppLocalizations l10n, GymBand band) =>
    switch (bandColourOf(band.color)?.name) {
      'Yellow' => l10n.bandYellow,
      'Orange' => l10n.bandOrange,
      'Red' => l10n.bandRed,
      'Pink' => l10n.bandPink,
      'Purple' => l10n.bandPurple,
      'Blue' => l10n.bandBlue,
      'Green' => l10n.bandGreen,
      'Brown' => l10n.bandBrown,
      'Black' => l10n.bandBlack,
      'Grey' => l10n.bandGrey,
      _ => l10n.bandOther,
    };
