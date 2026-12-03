import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/providers.dart';
import '../../../core/router.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/editor_sheet.dart';
import '../../../core/widgets/local_markdown.dart';
import '../../../core/widgets/sela_snack_bar.dart';
import '../../../core/widgets/stempel.dart';
import '../../../domain/engines/item_draft.dart';
import '../../../domain/engines/note_search.dart';
import '../../../domain/entities/item.dart';
import '../../items/providers.dart';

/// Writes or edits one note (markdown) with a preview toggle. Leaving the
/// screen (back or ✓) saves it; an empty new note is discarded.
class NoteEditorScreen extends ConsumerStatefulWidget {
  const NoteEditorScreen({super.key, this.noteId});

  /// Null = new note.
  final String? noteId;

  @override
  ConsumerState<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends ConsumerState<NoteEditorScreen> {
  final _title = TextEditingController();
  final _body = TextEditingController();
  final _tags = TextEditingController();
  Item? _note;
  bool _loading = true;
  bool _preview = false;
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final id = widget.noteId;
    final note = id == null
        ? null
        : await ref.read(itemRepositoryProvider).getById(id);
    if (!mounted) return;
    setState(() {
      _note = note;
      _title.text = note?.title ?? '';
      _body.text = note?.body ?? '';
      _tags.text = note?.tags.join(', ') ?? '';
      _preview = note != null && note.body.isNotEmpty;
      _loading = false;
    });
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    _tags.dispose();
    super.dispose();
  }

  ItemDraft get _draft => ItemDraft(
    type: ItemType.note,
    title: _title.text,
    body: _body.text,
    tags: parseTags(_tags.text),
  );

  /// Saves (when there is anything to save) and leaves the screen.
  Future<void> _saveAndClose({bool goToday = false}) async {
    if (_closing) return;
    _closing = true;
    final navigator = Navigator.of(context);
    final draft = _draft;
    if (!_loading && draft.validate() == null) {
      try {
        await ref.read(itemActionsProvider).saveDraft(draft, existing: _note);
      } on Object {
        if (mounted) {
          setState(() => _closing = false);
          ScaffoldMessenger.of(context).showSnackBar(
            selaSnackBar(
              content: Text(AppLocalizations.of(context).itemSaveFailed),
            ),
          );
        }
        return;
      }
    }
    if (!mounted) return;
    if (goToday) {
      context.go(AppRoutes.today);
    } else if (navigator.mounted) {
      navigator.pop();
    }
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(l10n.noteDeleteConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            key: const ValueKey('noteDeleteConfirm'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.actionDelete),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final note = _note;
    if (note != null) await ref.read(itemActionsProvider).delete(note);
    _closing = true;
    if (navigator.mounted) navigator.pop();
  }

  Widget _newNotePage(BuildContext context) {
    final t = SelaTokens.of(context);
    final l10n = AppLocalizations.of(context);
    final idn = Localizations.localeOf(context).languageCode == 'id';
    final labelStyle = SelaType.mono(11, color: t.inkMuted);
    final line = UnderlineInputBorder(borderSide: BorderSide(color: t.line));
    final field = OutlineInputBorder(
      borderRadius: BorderRadius.circular(3),
      borderSide: BorderSide(color: t.line),
    );
    return Scaffold(
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          key: const ValueKey('noteBack'),
                          tooltip: MaterialLocalizations.of(context)
                              .backButtonTooltip,
                          onPressed: _saveAndClose,
                          icon: const Icon(Icons.arrow_back, size: 20),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 44,
                            minHeight: 44,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            l10n.typeNote,
                            style: SelaType.display(28, color: t.ink),
                          ),
                        ),
                        IconButton(
                          key: const ValueKey('notePreviewToggle'),
                          tooltip: _preview ? l10n.noteWrite : l10n.notePreview,
                          icon: Icon(
                            _preview
                                ? Icons.edit_outlined
                                : Icons.visibility_outlined,
                            size: 18,
                          ),
                          onPressed: () => setState(() => _preview = !_preview),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    Material(
                      color: t.surface,
                      clipBehavior: Clip.antiAlias,
                      shape: RoundedRectangleBorder(
                        side: BorderSide(color: t.ink),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ColoredBox(
                            color: t.chrome,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 13,
                                vertical: 16,
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.edit_note_outlined,
                                    size: 18,
                                    color: t.onChrome,
                                  ),
                                  const SizedBox(width: 9),
                                  Expanded(
                                    child: Text(
                                      l10n.noteTicketHeading,
                                      style: SelaType.display(
                                        17,
                                        color: t.onChrome,
                                        weight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    l10n.noteTicketPersonal,
                                    style: SelaType.display(
                                      11,
                                      color: t.onChrome,
                                      weight: FontWeight.w600,
                                      tracking: .8,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const _NewNoteTear(),
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                TextField(
                                  key: const ValueKey('noteTitle'),
                                  controller: _title,
                                  minLines: 1,
                                  maxLines: null,
                                  textCapitalization:
                                      TextCapitalization.sentences,
                                  style: SelaType.display(
                                    28,
                                    color: t.ink,
                                    weight: FontWeight.w600,
                                    height: 1.2,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: l10n.labelTitle,
                                    hintStyle: SelaType.display(
                                      24,
                                      color: t.inkMuted,
                                      weight: FontWeight.w600,
                                      height: 1.2,
                                    ),
                                    isDense: true,
                                    filled: false,
                                    contentPadding: const EdgeInsets.only(
                                      top: 8,
                                      bottom: 10,
                                    ),
                                    border: line,
                                    enabledBorder: line,
                                    focusedBorder: UnderlineInputBorder(
                                      borderSide: BorderSide(color: t.ink),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 17),
                                Text(
                                  idn ? 'TAG · OPSIONAL' : 'TAGS · OPTIONAL',
                                  style: labelStyle,
                                ),
                                const SizedBox(height: 7),
                                TextField(
                                  key: const ValueKey('noteTags'),
                                  controller: _tags,
                                  style: TextStyle(fontSize: 16, color: t.ink),
                                  decoration: InputDecoration(
                                    hintText: l10n.labelTagsHint,
                                    isDense: true,
                                    filled: false,
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 12,
                                    ),
                                    prefixIcon: Padding(
                                      padding: const EdgeInsets.only(
                                        left: 10,
                                        right: 9,
                                      ),
                                      child: Text(
                                        '#',
                                        style: TextStyle(
                                          fontSize: 18,
                                          color: t.inkMuted,
                                        ),
                                      ),
                                    ),
                                    prefixIconConstraints: const BoxConstraints(
                                      minWidth: 28,
                                    ),
                                    border: field,
                                    enabledBorder: field,
                                    focusedBorder: field.copyWith(
                                      borderSide: BorderSide(color: t.ink),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const DashedLine(),
                          ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 235),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: _preview
                                  ? _body.text.trim().isEmpty
                                        ? Text(
                                            l10n.noteEmptyPreview,
                                            style: TextStyle(color: t.inkMuted),
                                          )
                                        : LocalMarkdown(
                                            key: const ValueKey('notePreview'),
                                            data: _body.text,
                                            selectable: true,
                                          )
                                  : TextField(
                                      key: const ValueKey('noteBody'),
                                      controller: _body,
                                      minLines: 6,
                                      maxLines: null,
                                      keyboardType: TextInputType.multiline,
                                      style: TextStyle(
                                        fontSize: 16,
                                        height: 2,
                                        color: t.ink,
                                      ),
                                      decoration: InputDecoration(
                                        hintText: l10n.noteBodyHint,
                                        isDense: true,
                                        filled: false,
                                        contentPadding: EdgeInsets.zero,
                                        border: InputBorder.none,
                                        enabledBorder: InputBorder.none,
                                        focusedBorder: InputBorder.none,
                                      ),
                                    ),
                            ),
                          ),
                          const _NewNoteTear(),
                          ColoredBox(
                            color: t.surfaceAlt,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              child: Row(
                                children: [
                                  Text(
                                    'MARKDOWN',
                                    style: SelaType.mono(10, color: t.inkMuted),
                                  ),
                                  const SizedBox(width: 12),
                                  const Spacer(),
                                  FilledButton.icon(
                                    key: const ValueKey('noteSave'),
                                    onPressed: _saveAndClose,
                                    icon: const Icon(Icons.check, size: 18),
                                    iconAlignment: IconAlignment.end,
                                    label: Text(
                                      l10n.actionSave,
                                      style: SelaType.display(
                                        17,
                                        color: t.onBrand,
                                        weight: FontWeight.w600,
                                      ),
                                    ),
                                    style: FilledButton.styleFrom(
                                      minimumSize: const Size(123, 44),
                                      backgroundColor: t.brand,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(3),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        KeyedSubtree(
                          key: const ValueKey('noteDelete'),
                          child: Transform.rotate(
                            angle: -0.052,
                            child: OutlinedButton.icon(
                              key: const ValueKey('itemDelete'),
                              onPressed: _delete,
                              icon: const Icon(Icons.delete_outline, size: 16),
                              label: Text(l10n.actionDelete),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: t.danger,
                                textStyle: SelaType.display(
                                  15,
                                  weight: FontWeight.w600,
                                ),
                                side: BorderSide(color: t.danger),
                                minimumSize: const Size(88, 44),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            idn
                                ? 'Hanya di perangkat ini'
                                : 'Only on this device',
                            textAlign: TextAlign.end,
                            style: TextStyle(color: t.inkMuted, fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    final idn = Localizations.localeOf(context).languageCode == 'id';
    return PopScope(
      canPop: _closing,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _saveAndClose();
      },
      child: widget.noteId == null
          ? _newNotePage(context)
          : Scaffold(
              appBar: AppBar(
                leadingWidth: 52,
                titleSpacing: 0,
                title: Text(_note == null ? l10n.noteNew : l10n.typeNote),
                actions: [
                  IconButton(
                    key: const ValueKey('notePreviewToggle'),
                    tooltip: _preview ? l10n.noteWrite : l10n.notePreview,
                    icon: Icon(
                      _preview
                          ? Icons.edit_outlined
                          : Icons.visibility_outlined,
                    ),
                    onPressed: () => setState(() => _preview = !_preview),
                  ),
                ],
              ),
              body: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(SelaSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Material(
                            color: t.surface,
                            clipBehavior: Clip.antiAlias,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4),
                              side: BorderSide(color: t.ink),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                ColoredBox(
                                  color: t.chrome,
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.edit_note,
                                          color: t.onChrome,
                                          size: 20,
                                        ),
                                        const SizedBox(width: 9),
                                        Expanded(
                                          child: Text(
                                            l10n.noteTicketHeading,
                                            style: SelaType.display(
                                              18,
                                              color: t.onChrome,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          l10n.noteTicketPersonal,
                                          style: SelaType.display(
                                            11,
                                            color: t.onChrome,
                                            tracking: 1,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const _NoteTear(),
                                Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Text(
                                        l10n.labelTitle.toUpperCase(),
                                        style: SelaType.mono(
                                          11,
                                          color: t.inkMuted,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      TextField(
                                        key: const ValueKey('noteTitle'),
                                        controller: _title,
                                        style: SelaType.display(
                                          28,
                                          color: t.ink,
                                        ),
                                        minLines: 1,
                                        maxLines: null,
                                        textCapitalization:
                                            TextCapitalization.sentences,
                                        decoration: InputDecoration(
                                          hintText: l10n.labelTitle,
                                          contentPadding: const EdgeInsets.only(
                                            bottom: 10,
                                          ),
                                          isDense: true,
                                          filled: false,
                                          border: UnderlineInputBorder(
                                            borderSide: BorderSide(
                                              color: t.line,
                                            ),
                                          ),
                                          enabledBorder: UnderlineInputBorder(
                                            borderSide: BorderSide(
                                              color: t.line,
                                            ),
                                          ),
                                          focusedBorder: UnderlineInputBorder(
                                            borderSide: BorderSide(
                                              color: t.ink,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 18),
                                      Text(
                                        idn
                                            ? 'TAG · OPSIONAL'
                                            : 'TAGS · OPTIONAL',
                                        style: SelaType.mono(
                                          11,
                                          color: t.inkMuted,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      TextField(
                                        key: const ValueKey('noteTags'),
                                        controller: _tags,
                                        decoration: InputDecoration(
                                          hintText: l10n.labelTagsHint,
                                          prefixIcon: const Icon(Icons.tag),
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                horizontal: 12,
                                                vertical: 12,
                                              ),
                                          border: OutlineInputBorder(
                                            borderSide: BorderSide(
                                              color: t.line,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              2,
                                            ),
                                          ),
                                          enabledBorder: OutlineInputBorder(
                                            borderSide: BorderSide(
                                              color: t.line,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              2,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const DashedLine(),
                                Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      minHeight: 235,
                                    ),
                                    child: _preview
                                        ? _body.text.trim().isEmpty
                                              ? Text(
                                                  l10n.noteEmptyPreview,
                                                  style: TextStyle(
                                                    color: t.inkMuted,
                                                  ),
                                                )
                                              : LocalMarkdown(
                                                  key: const ValueKey(
                                                    'notePreview',
                                                  ),
                                                  data: _body.text,
                                                  selectable: true,
                                                )
                                        : TextField(
                                            key: const ValueKey('noteBody'),
                                            controller: _body,
                                            minLines: 7,
                                            maxLines: null,
                                            keyboardType:
                                                TextInputType.multiline,
                                            style: TextStyle(
                                              fontSize: 16,
                                              height: 2,
                                              color: t.ink,
                                            ),
                                            decoration: InputDecoration(
                                              hintText: l10n.noteBodyHint,
                                              filled: false,
                                              contentPadding: EdgeInsets.zero,
                                              border: InputBorder.none,
                                              enabledBorder: InputBorder.none,
                                              focusedBorder: InputBorder.none,
                                            ),
                                          ),
                                  ),
                                ),
                                const _NoteTear(),
                                ColoredBox(
                                  color: t.surfaceAlt,
                                  child: Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Row(
                                      children: [
                                        Text(
                                          'MARKDOWN',
                                          style: SelaType.mono(
                                            10,
                                            color: t.inkMuted,
                                          ),
                                        ),
                                        const Spacer(),
                                        FilledButton.icon(
                                          key: const ValueKey('noteSave'),
                                          onPressed: _saveAndClose,
                                          style: FilledButton.styleFrom(
                                            minimumSize: const Size(123, 44),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(2),
                                            ),
                                          ),
                                          icon: const Icon(
                                            Icons.check,
                                            size: 18,
                                          ),
                                          iconAlignment: IconAlignment.end,
                                          label: Text(l10n.actionSave),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(top: 18),
                            child: Row(
                              children: [
                                if (_note != null)
                                  KeyedSubtree(
                                    key: const ValueKey('noteDelete'),
                                    child: DeleteStampButton(
                                      onPressed: _delete,
                                    ),
                                  ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Text(
                                    idn
                                        ? 'Hanya di perangkat ini'
                                        : 'Only on this device',
                                    textAlign: TextAlign.end,
                                    style: TextStyle(
                                      color: t.inkMuted,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
    );
  }
}

class _NoteTear extends StatelessWidget {
  const _NoteTear();
  @override
  Widget build(BuildContext context) {
    final t = SelaTokens.of(context);
    return SizedBox(
      height: 14,
      child: Stack(
        clipBehavior: Clip.hardEdge,
        alignment: Alignment.center,
        children: [
          const DashedLine(),
          for (final left in [true, false])
            Positioned(
              left: left ? -7 : null,
              right: left ? null : -7,
              child: Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: t.background,
                  shape: BoxShape.circle,
                  border: Border.all(color: t.ink),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A tear line overlaid at the join, without adding a band of vertical space.
class _NewNoteTear extends StatelessWidget {
  const _NewNoteTear();
  @override
  Widget build(BuildContext context) {
    final t = SelaTokens.of(context);
    return SizedBox(
      height: 1,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          const Positioned(left: 0, right: 0, top: -0.5, child: DashedLine()),
          for (final left in [true, false])
            Positioned(
              left: left ? -7 : null,
              right: left ? null : -7,
              top: -6.5,
              child: Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: t.background,
                  shape: BoxShape.circle,
                  border: Border.all(color: t.ink),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
