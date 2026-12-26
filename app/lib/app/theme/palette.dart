import 'package:material_ui/material_ui.dart';

/// The app's colour tokens: a warm off-white page, white cards and a teal
/// accent. Read as `context.c.<token>`; [light] and [dark] are the two
/// instances installed by `appTheme`.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  final Color bg, card, bd, bds, divider, tx, mu, li;

  /// [acd] is the darker accent for text on [acl] (chips, breath word).
  final Color ac,
      acl,
      acd,
      ex,
      exl,
      bl,
      bll,
      pu,
      pul,
      am,
      aml,
      gr,
      grl,
      rd,
      rdl;
  final Color seg, sega, inputBg;

  /// Page background gradient, top and bottom stop (see `AppBackground`).
  final Color bgTop, bgBottom;

  /// Hairline around highlighted glass shapes.
  final Color glassRim;

  /// Translucent fill for cards that let the page gradient show through.
  final Color cardGlass;

  /// Text / icon colour on an accent fill.
  final Color onAccent;

  /// Fixed dark overlay and its text colour (video overlays); same in both
  /// modes.
  final Color scrim, onScrim;

  /// Inverse surface (offline banner, selected chip) and its
  /// content: dark on light in the light theme, light on dark in the dark one.
  final Color inverse, onInverse;

  const AppPalette({
    required this.bg,
    required this.card,
    required this.bd,
    required this.bds,
    required this.divider,
    required this.tx,
    required this.mu,
    required this.li,
    required this.ac,
    required this.acl,
    required this.acd,
    required this.ex,
    required this.exl,
    required this.bl,
    required this.bll,
    required this.pu,
    required this.pul,
    required this.am,
    required this.aml,
    required this.gr,
    required this.grl,
    required this.rd,
    required this.rdl,
    required this.seg,
    required this.sega,
    required this.inputBg,
    required this.onAccent,
    required this.scrim,
    required this.onScrim,
    required this.inverse,
    required this.onInverse,
    required this.bgTop,
    required this.bgBottom,
    required this.glassRim,
    required this.cardGlass,
  });

  static const light = AppPalette(
    bg: Color(0xFFF6F5F2),
    card: Color(0xFFFFFFFF),
    bd: Color(0x0A000000),
    bds: Color(0x14000000),
    divider: Color(0x08000000),
    tx: Color(0xFF1A1D21),
    mu: Color(0xFF6B7280),
    li: Color(0xFF9CA3AF),
    ac: Color(0xFF3B8C8C),
    acl: Color(0xFFE8F4F4),
    acd: Color(0xFF2F7272),
    ex: Color(0xFFD6337A),
    exl: Color(0xFFFBEAF2),
    bl: Color(0xFF4A90D9),
    bll: Color(0xFFEBF3FB),
    pu: Color(0xFF7C5CBF),
    pul: Color(0xFFF3EEFF),
    am: Color(0xFFD4A017),
    aml: Color(0xFFFFF8E1),
    gr: Color(0xFF2E7D5B),
    grl: Color(0xFFE8F5E9),
    rd: Color(0xFFC0392B),
    rdl: Color(0xFFFDECEA),
    seg: Color(0xFFF3F4F6),
    sega: Color(0xFFFFFFFF),
    inputBg: Color(0xFFF8F8F6),
    onAccent: Color(0xFFFFFFFF),
    scrim: Color(0x99000000),
    onScrim: Color(0xFFFFFFFF),
    inverse: Color(0xFF1A1D21),
    onInverse: Color(0xFFFFFFFF),
    bgTop: Color(0xFFEAF4F3),
    bgBottom: Color(0xFFF7F8F7),
    glassRim: Color(0x80FFFFFF),
    cardGlass: Color(0xCCFFFFFF),
  );

  /// Neutral dark grey surfaces, white-alpha borders, lightened accents.
  static const dark = AppPalette(
    bg: Color(0xFF121315),
    card: Color(0xFF1C1D20),
    bd: Color(0x14FFFFFF),
    bds: Color(0x24FFFFFF),
    divider: Color(0x14FFFFFF),
    tx: Color(0xFFF2F3F5),
    mu: Color(0xFF9CA3AF),
    li: Color(0xFF6B7280),
    ac: Color(0xFF5BB5B5),
    acl: Color(0xFF1B3535),
    acd: Color(0xFF8FD0D0),
    ex: Color(0xFFF0649F),
    exl: Color(0xFF3A1D2A),
    bl: Color(0xFF6AAEF0),
    bll: Color(0xFF1B2C3F),
    pu: Color(0xFFA48CE0),
    pul: Color(0xFF2A2340),
    am: Color(0xFFE3B341),
    aml: Color(0xFF3A2F12),
    gr: Color(0xFF4CC38A),
    grl: Color(0xFF173226),
    rd: Color(0xFFEF6B5E),
    rdl: Color(0xFF3D1E1B),
    seg: Color(0xFF2A2B2F),
    sega: Color(0xFF3A3B40),
    inputBg: Color(0xFF17181A),
    onAccent: Color(0xFF0A1A1A),
    scrim: Color(0x99000000),
    onScrim: Color(0xFFFFFFFF),
    inverse: Color(0xFFF2F3F5),
    onInverse: Color(0xFF1A1D21),
    bgTop: Color(0xFF121315),
    bgBottom: Color(0xFF141A1A),
    glassRim: Color(0x14FFFFFF),
    cardGlass: Color(0xD91C1D20),
  );

  /// Empty part of a ring or dial (slider, countdown): the accent at low
  /// opacity, clearly visible on both the light and the dark background
  /// (unlike [seg], which is almost the page colour).
  Color get ringTrack => ac.withValues(alpha: 0.32);

  @override
  AppPalette copyWith({
    Color? bg,
    Color? card,
    Color? bd,
    Color? bds,
    Color? divider,
    Color? tx,
    Color? mu,
    Color? li,
    Color? ac,
    Color? acl,
    Color? acd,
    Color? ex,
    Color? exl,
    Color? bl,
    Color? bll,
    Color? pu,
    Color? pul,
    Color? am,
    Color? aml,
    Color? gr,
    Color? grl,
    Color? rd,
    Color? rdl,
    Color? seg,
    Color? sega,
    Color? inputBg,
    Color? onAccent,
    Color? scrim,
    Color? onScrim,
    Color? inverse,
    Color? onInverse,
    Color? bgTop,
    Color? bgBottom,
    Color? glassRim,
    Color? cardGlass,
  }) => AppPalette(
    bg: bg ?? this.bg,
    card: card ?? this.card,
    bd: bd ?? this.bd,
    bds: bds ?? this.bds,
    divider: divider ?? this.divider,
    tx: tx ?? this.tx,
    mu: mu ?? this.mu,
    li: li ?? this.li,
    ac: ac ?? this.ac,
    acl: acl ?? this.acl,
    acd: acd ?? this.acd,
    ex: ex ?? this.ex,
    exl: exl ?? this.exl,
    bl: bl ?? this.bl,
    bll: bll ?? this.bll,
    pu: pu ?? this.pu,
    pul: pul ?? this.pul,
    am: am ?? this.am,
    aml: aml ?? this.aml,
    gr: gr ?? this.gr,
    grl: grl ?? this.grl,
    rd: rd ?? this.rd,
    rdl: rdl ?? this.rdl,
    seg: seg ?? this.seg,
    sega: sega ?? this.sega,
    inputBg: inputBg ?? this.inputBg,
    onAccent: onAccent ?? this.onAccent,
    scrim: scrim ?? this.scrim,
    onScrim: onScrim ?? this.onScrim,
    inverse: inverse ?? this.inverse,
    onInverse: onInverse ?? this.onInverse,
    bgTop: bgTop ?? this.bgTop,
    bgBottom: bgBottom ?? this.bgBottom,
    glassRim: glassRim ?? this.glassRim,
    cardGlass: cardGlass ?? this.cardGlass,
  );

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppPalette(
      bg: l(bg, other.bg),
      card: l(card, other.card),
      bd: l(bd, other.bd),
      bds: l(bds, other.bds),
      divider: l(divider, other.divider),
      tx: l(tx, other.tx),
      mu: l(mu, other.mu),
      li: l(li, other.li),
      ac: l(ac, other.ac),
      acl: l(acl, other.acl),
      acd: l(acd, other.acd),
      ex: l(ex, other.ex),
      exl: l(exl, other.exl),
      bl: l(bl, other.bl),
      bll: l(bll, other.bll),
      pu: l(pu, other.pu),
      pul: l(pul, other.pul),
      am: l(am, other.am),
      aml: l(aml, other.aml),
      gr: l(gr, other.gr),
      grl: l(grl, other.grl),
      rd: l(rd, other.rd),
      rdl: l(rdl, other.rdl),
      seg: l(seg, other.seg),
      sega: l(sega, other.sega),
      inputBg: l(inputBg, other.inputBg),
      onAccent: l(onAccent, other.onAccent),
      scrim: l(scrim, other.scrim),
      onScrim: l(onScrim, other.onScrim),
      inverse: l(inverse, other.inverse),
      onInverse: l(onInverse, other.onInverse),
      bgTop: l(bgTop, other.bgTop),
      bgBottom: l(bgBottom, other.bgBottom),
      glassRim: l(glassRim, other.glassRim),
      cardGlass: l(cardGlass, other.cardGlass),
    );
  }
}
