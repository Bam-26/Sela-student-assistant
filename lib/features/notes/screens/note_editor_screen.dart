import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/providers.dart';
import '../../../core/theme/tokens.dart';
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
  Future<void> _saveAndClose() async {
    if (_closing) return;
    _closing = true;
    final navigator = Navigator.of(context);
    final draft = _draft;
    if (!_loading && draft.validate() == null) {
      await ref.read(itemActionsProvider).saveDraft(draft, existing: _note);
    }
    if (navigator.mounted) navigator.pop();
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    final text = Theme.of(context).textTheme;
    return PopScope(
      canPop: _closing,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _saveAndClose();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_note == null ? l10n.noteNew : l10n.typeNote),
          actions: [
            IconButton(
              key: const ValueKey('notePreviewToggle'),
              tooltip: _preview ? l10n.noteWrite : l10n.notePreview,
              icon: Icon(
                _preview ? Icons.edit_outlined : Icons.visibility_outlined,
              ),
              onPressed: () => setState(() => _preview = !_preview),
            ),
            if (_note != null)
              IconButton(
                key: const ValueKey('noteDelete'),
                tooltip: l10n.actionDelete,
                icon: const Icon(Icons.delete_outline),
                onPressed: _delete,
              ),
            IconButton(
              key: const ValueKey('noteSave'),
              tooltip: l10n.actionSave,
              icon: const Icon(Icons.check),
              onPressed: _saveAndClose,
            ),
          ],
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(SelaSpacing.lg),
                children: [
                  TextField(
                    key: const ValueKey('noteTitle'),
                    controller: _title,
                    style: text.titleLarge,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      hintText: l10n.labelTitle,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      filled: false,
                    ),
                  ),
                  TextField(
                    key: const ValueKey('noteTags'),
                    controller: _tags,
                    decoration: InputDecoration(
                      labelText: l10n.labelTags,
                      hintText: l10n.labelTagsHint,
                      prefixIcon: const Icon(Icons.tag),
                    ),
                  ),
                  const SizedBox(height: SelaSpacing.lg),
                  if (_preview)
                    _body.text.trim().isEmpty
                        ? Text(
                            l10n.noteEmptyPreview,
                            style: TextStyle(color: t.inkMuted),
                          )
                        : MarkdownBody(
                            key: const ValueKey('notePreview'),
                            data: _body.text,
                            selectable: true,
                          )
                  else
                    TextField(
                      key: const ValueKey('noteBody'),
                      controller: _body,
                      minLines: 12,
                      maxLines: null,
                      keyboardType: TextInputType.multiline,
                      decoration: InputDecoration(hintText: l10n.noteBodyHint),
                    ),
                ],
              ),
      ),
    );
  }
}
