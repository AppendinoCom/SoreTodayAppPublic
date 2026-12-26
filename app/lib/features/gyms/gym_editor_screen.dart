import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../data/gym_providers.dart';
import '../../data/prefs_provider.dart';
import '../../domain/gym/gym.dart';
import '../../domain/settings/app_prefs.dart';
import '../../l10n/generated/app_localizations.dart';
import '../common/stats/gym_item_labels.dart';
import 'gym_actions.dart';
import 'gym_editor_logic.dart';
import 'gym_editor_sections.dart';
import 'gym_selected_summary.dart';
import 'gym_widgets.dart';
import '../common/glass/glass.dart';
import '../common/unsaved_changes.dart';

/// Makes a gym or changes one: its name, the items of the catalogue it
/// has, the weights it has, a note. A new gym can start from a preset.
class GymEditorScreen extends ConsumerStatefulWidget {
  const GymEditorScreen({this.gymId, super.key});

  /// The gym to edit; `null` makes a new one.
  final String? gymId;

  @override
  ConsumerState<GymEditorScreen> createState() => _GymEditorScreenState();
}

class _GymEditorScreenState extends ConsumerState<GymEditorScreen> {
  final _name = TextEditingController();
  final _note = TextEditingController();
  final _search = TextEditingController();
  var _draft = const GymDraft();

  /// The drawing of each tile, to scroll to it from the summary.
  final _tileKeys = <String, GlobalKey>{};
  Gym? _original;
  bool _filled = false;
  bool _saving = false;

  bool get _isNew => widget.gymId == null;

  /// Whether leaving now would lose something: compared with the gym as
  /// saved, so a change undone asks nothing.
  bool get _isDirty =>
      !_saving &&
      _draft.differsFrom(_original, name: _name.text, note: _note.text);

  @override
  void dispose() {
    _name.dispose();
    _note.dispose();
    _search.dispose();
    super.dispose();
  }

  /// Takes over the gym being edited, once it is loaded.
  void _fill(List<Gym> gyms) {
    if (_filled) return;
    _filled = true;
    final gym = gyms.firstWhereOrNull((gym) => gym.id == widget.gymId);
    if (gym == null) return;
    _original = gym;
    _name.text = gym.name;
    _note.text = gym.note ?? '';
    _draft = GymDraft.of(gym);
  }

  void _change(GymDraft draft) {
    HapticFeedback.selectionClick();
    setState(() => _draft = draft);
  }

  void _usePreset(GymPreset preset) {
    final l10n = AppLocalizations.of(context);
    _change(_draft.withPreset(preset));
    final presetNames = {
      for (final preset in GymPreset.values) presetLabel(l10n, preset),
    };
    if (_name.text.trim().isEmpty || presetNames.contains(_name.text)) {
      _name.text = presetLabel(l10n, preset);
    }
  }

  /// Scrolls the list to the tile of [id]; a search that hides it is
  /// cleared first.
  void _show(String id) {
    if (_search.text.isNotEmpty) setState(_search.clear);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final tile = _tileKeys[id]?.currentContext;
      if (tile == null || !tile.mounted) return;
      Scrollable.ensureVisible(
        tile,
        alignment: 0.4,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    });
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(gymsProvider.notifier);
    final name = _name.text.trim();
    final note = _note.text.trim();
    final base = _original ?? controller.draft();
    await controller.save(
      _draft
          .applyTo(base)
          .copyWith(
            name: name.isEmpty ? l10n.gymDefaultName : name,
            note: () => note.isEmpty ? null : note,
          ),
    );
    if (mounted) context.pop();
  }

  Future<void> _duplicate(Gym gym) async {
    await duplicateGym(context, ref, gym);
    if (mounted) context.pop();
  }

  Future<void> _delete(Gym gym) async {
    final deleted = await deleteGym(context, ref, gym);
    if (deleted && mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final gyms = ref.watch(gymsProvider).value;
    if (gyms != null) _fill(gyms);
    return UnsavedChangesGuard(
      isDirty: gyms != null && _isDirty,
      onSave: _save,
      child: GestureDetector(
        onTap: FocusManager.instance.primaryFocus?.unfocus,
        child: PageScaffold(
          extendBodyBehindAppBar: true,
          appBar: GlassAppBar(title: Text(_isNew ? l10n.gymNew : l10n.gymEdit)),
          body: Builder(
            // Below the scaffold: its context knows the room the bars take.
            builder: (context) => gyms == null
                ? const Center(child: CircularProgressIndicator())
                : _form(context),
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: FilledButton(
                key: const Key('gym_save'),
                onPressed: gyms == null || _saving ? null : _save,
                child: Text(l10n.actionSave),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _form(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    final prefs = ref.watch(prefsProvider).value ?? const AppPrefs();
    final shown = GymDraft.shown(
      _search.text,
      nameOf: (item) => gymItemLabel(AppLocalizations.of(context), item.id),
    );
    // A column, not a lazy list: every tile is there for the summary to
    // scroll to.
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24).underBars(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          EditorLabel(l10n.gymName),
          TextField(
            key: const Key('gym_name'),
            controller: _name,
            onChanged: (_) => setState(() {}),
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            style: AppText.bodyLg.copyWith(color: c.tx),
            decoration: InputDecoration(hintText: l10n.gymNameHint),
          ),
          if (_isNew) ...[
            EditorLabel(l10n.gymPresets),
            PresetRow(onPreset: _usePreset),
          ],
          EditorLabel(
            l10n.gymEquipment,
            trailing: Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Text(
                l10n.gymSelectedCount(_draft.equipment.length),
                style: AppText.caption.copyWith(color: c.li),
              ),
            ),
          ),
          GymSelectedSummary(draft: _draft, onShow: _show),
          TextField(
            key: const Key('gym_search'),
            controller: _search,
            onChanged: (_) => setState(() {}),
            textInputAction: TextInputAction.search,
            style: AppText.bodyLg.copyWith(color: c.tx),
            decoration: InputDecoration(
              hintText: l10n.gymSearchHint,
              prefixIcon: Icon(Icons.search_rounded, color: c.mu),
              suffixIcon: _search.text.isEmpty
                  ? null
                  : IconButton(
                      icon: Icon(Icons.close_rounded, color: c.mu),
                      onPressed: () => setState(_search.clear),
                    ),
            ),
          ),
          if (shown.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(
                l10n.gymSearchNone(_search.text.trim()),
                textAlign: TextAlign.center,
                style: AppText.secondary.copyWith(color: c.mu),
              ),
            ),
          for (final MapEntry(key: category, value: items) in shown.entries)
            CategorySection(
              category: category,
              items: items,
              draft: _draft,
              tileKeyOf: (id) => _tileKeys.putIfAbsent(id, GlobalKey.new),
              onToggle: (id) => _change(_draft.toggled(id)),
              onAll: (on) => _change(_draft.withCategory(category, on: on)),
            ),
          WeightsSection(
            draft: _draft,
            unit: prefs.weightUnit,
            settings: prefs.plates,
            onChanged: (weights) =>
                setState(() => _draft = _draft.copyWith(weights: weights)),
          ),
          EditorLabel(l10n.gymNote),
          TextField(
            key: const Key('gym_note'),
            controller: _note,
            onChanged: (_) => setState(() {}),
            minLines: 2,
            maxLines: 5,
            textCapitalization: TextCapitalization.sentences,
            style: AppText.bodyLg.copyWith(color: c.tx),
            decoration: InputDecoration(hintText: l10n.gymNoteHint),
          ),
          if (_original case final original?) _actions(context, original),
        ],
      ),
    );
  }

  Widget _actions(BuildContext context, Gym original) {
    final l10n = AppLocalizations.of(context);
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 12,
        children: [
          TextButton.icon(
            key: const Key('gym_duplicate'),
            onPressed: () => _duplicate(original),
            icon: const Icon(Icons.copy_rounded, size: 18),
            label: Text(l10n.gymDuplicate),
          ),
          TextButton.icon(
            key: const Key('gym_delete'),
            onPressed: () => _delete(original),
            style: TextButton.styleFrom(foregroundColor: c.rd),
            icon: const Icon(Icons.delete_outline_rounded, size: 18),
            label: Text(l10n.gymDelete),
          ),
        ],
      ),
    );
  }
}
