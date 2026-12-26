import '../../../domain/gym/equipment_catalogue.dart';
import '../../../domain/library/equipment.dart';
import 'accessory_glyphs.dart';
import 'cable_glyphs.dart';
import 'cardio_glyphs.dart';
import 'coarse_glyphs.dart';
import 'free_weight_glyphs.dart';
import 'leg_machine_glyphs.dart';
import 'machine_glyphs.dart';
import 'glyph_pen.dart';
import 'rack_glyphs.dart';

/// The drawings of the catalogue icon keys. A key that is also an id of the
/// coarse vocabulary (dumbbell, barbell, band, ...) and is the same thing
/// keeps the coarse drawing and is not repeated here.
const Map<String, GlyphDrawing> _iconGlyphs = {
  ...freeWeightGlyphs,
  ...rackGlyphs,
  ...cableGlyphs,
  ...machineGlyphs,
  ...legMachineGlyphs,
  ...cardioGlyphs,
  ...accessoryGlyphs,
};

/// Whether [iconKey] (a [CatalogueItem.icon]) has a drawing.
bool hasGlyph(String iconKey) =>
    _iconGlyphs.containsKey(iconKey) || coarseGlyphs.containsKey(iconKey);

/// The drawing of [id]: a catalogue item by its icon key, else [id] as an
/// icon key, else a coarse vocabulary id; a dumbbell for anything else.
GlyphDrawing glyphOf(String? id) {
  if (id == null) return _fallback;
  final icon = catalogueItem(id)?.icon;
  return (icon == null ? null : _drawingOf(icon)) ??
      _drawingOf(id) ??
      _fallback;
}

GlyphDrawing? _drawingOf(String key) => _iconGlyphs[key] ?? coarseGlyphs[key];

final GlyphDrawing _fallback = coarseGlyphs[Equipment.dumbbell]!;
