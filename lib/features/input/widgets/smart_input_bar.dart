import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/haptics.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/sela_mascot.dart';
import '../../../domain/entities/item.dart';
import '../../../domain/entities/time_types.dart';
import '../../../domain/parsing/local_parser.dart';
import '../../../domain/parsing/parse_outcome.dart';
import '../../../domain/parsing/parse_result.dart';
import '../../../domain/parsing/smart_parse.dart';
import '../../../domain/services/ai_service.dart';
import '../../items/widgets/item_editor_sheet.dart';
import '../../schedule/providers.dart';
import '../../wishlist/widgets/wish_editor_sheet.dart';
import '../providers.dart';
import 'chip_editors.dart';
import 'parse_preview_card.dart';

/// The pinned "Tell Sela anything…" bar (SPEC F6): typing shows a live
/// preview (offline parser); Enter parses fully (AI when unsure) and saves
/// right away when confident, otherwise shows the preview card.
class SmartInputBar extends ConsumerStatefulWidget {
  const SmartInputBar({
    super.key,
    required this.mood,
    required this.onManualAdd,
  });

  final SelaMood mood;

  /// The "+" button: the manual add sheet.
  final VoidCallback onManualAdd;

  static const debounce = Duration(milliseconds: 300);

  @override
  ConsumerState<SmartInputBar> createState() => _SmartInputBarState();
}

class _SmartInputBarState extends ConsumerState<SmartInputBar> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  Timer? _debounce;

  /// Bumped on every new parse so stale async results are ignored.
  int _generation = 0;
  ParseResult? _result;
  String _parsedText = '';
  bool _submitted = false;
  bool _edited = false;
  bool _busy = false;

  /// True while a save runs, so a second Enter / Save can't save twice.
  bool _saving = false;
  ParseProblem? _problem;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onChanged(String text) {
    _debounce?.cancel();
    if (text.trim().isEmpty) {
      _generation++;
      setState(_reset);
      return;
    }
    _debounce = Timer(SmartInputBar.debounce, () => _preview(text));
  }

  void _prefill(String text) {
    _controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    _focus.requestFocus();
    _onChanged(text);
  }

  void _reset() {
    _result = null;
    _parsedText = '';
    _submitted = false;
    _edited = false;
    _busy = false;
    _problem = null;
  }

  Future<void> _preview(String text) async {
    final gen = ++_generation;
    final r = await ref.read(smartInputProvider).parseLocal(text);
    if (!mounted || gen != _generation) return;
    setState(() {
      _result = r;
      _parsedText = text;
      _submitted = false;
      _edited = false;
      _problem = null;
    });
  }

  Future<void> _submit() async {
    final text = _controller.text;
    if (text.trim().isEmpty || _saving) return;
    _debounce?.cancel();
    // The user already reviewed (edited) this preview: Enter saves it.
    final current = _result;
    if (current != null && _edited && _parsedText == text) {
      await _save(current);
      return;
    }
    final gen = ++_generation;
    setState(() => _busy = true);
    final r = await ref.read(smartInputProvider).parse(text);
    if (!mounted || gen != _generation) return;
    if (r.confidence >= LocalParser.autoSaveThreshold) {
      setState(() => _busy = false);
      await _save(r);
      return;
    }
    setState(() {
      _result = r;
      _parsedText = text;
      _submitted = true;
      _edited = false;
      _busy = false;
      _problem = null;
    });
  }

  Future<void> _save(ParseResult r) async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    final ParseOutcome saved;
    try {
      saved = await ref.read(smartInputProvider).save(r);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
    final outcome = saved;
    if (!mounted) return;
    if (outcome is ProblemOutcome) {
      setState(() {
        _result = r;
        _parsedText = _controller.text;
        _submitted = true;
        _problem = outcome.problem;
      });
      return;
    }
    Haptics.success();
    _generation++;
    _controller.clear();
    setState(_reset);
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.inputSaved(parseTypeLabel(l10n, r.type)))),
    );
  }

  Future<void> _edit(ParseResult r, ItemType type) async {
    final now = ref.read(clockProvider).now();
    final today = LocalDate.fromDateTime(now);
    final saved = type == ItemType.someday
        ? await showWishEditor(context, prefill: _wishDraft(r, now))
        : await showItemEditor(
            context,
            type: type,
            title: r.title,
            date: r.date ?? (r.start != null ? today : null),
            startMinutes: type == ItemType.event ? r.start : null,
            endMinutes: type == ItemType.event ? r.end : null,
            estimateMinutes: r.estimateMinutes,
            tags: r.tags,
          );
    if (saved == null || !mounted) return;
    _generation++;
    _controller.clear();
    setState(_reset);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(inputPrefillProvider, (_, text) {
      if (text == null) return;
      ref.read(inputPrefillProvider.notifier).clear();
      _prefill(text);
    });
    final t = SelaTokens.of(context);
    final l10n = AppLocalizations.of(context);
    final courses = ref.watch(coursesProvider).value ?? const [];
    final today = ref.watch(todayProvider);
    final aiUsable = ref.watch(aiStatusProvider) == AiStatus.ready;
    final currency = ref.watch(
      settingsProvider.select((s) => s.value?.currency ?? 'MYR'),
    );
    final r = _result;
    final itemType = r == null ? null : _itemTypeOf(r.type);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        SelaSpacing.lg,
        SelaSpacing.sm,
        SelaSpacing.lg,
        SelaSpacing.md,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (r != null) ...[
            ParsePreviewCard(
              text: _parsedText,
              result: r,
              today: today,
              courses: courses,
              mood: widget.mood,
              busy: _busy || _saving,
              currency: currency,
              problem: _problem,
              notUnderstood: isNotUnderstood(r) && (_submitted || !aiUsable),
              onChanged: (next) => setState(() {
                _result = next;
                _edited = true;
                _problem = null;
              }),
              onSave: () => _save(r),
              onClose: () {
                _generation++;
                setState(_reset);
              },
              onEdit: itemType == null ? null : () => _edit(r, itemType),
            ),
            const SizedBox(height: SelaSpacing.sm),
          ],
          Row(
            children: [
              Expanded(child: _field(t, l10n)),
              const SizedBox(width: SelaSpacing.sm),
              IconButton.filled(
                key: const ValueKey('addButton'),
                tooltip: l10n.actionAdd,
                iconSize: 28,
                constraints: const BoxConstraints.tightFor(
                  width: 56,
                  height: 56,
                ),
                onPressed: widget.onManualAdd,
                icon: const Icon(Icons.add),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _field(SelaTokens t, AppLocalizations l10n) => Material(
    key: const ValueKey('inputBar'),
    color: t.surface,
    elevation: 2,
    shadowColor: Colors.black26,
    shape: StadiumBorder(side: BorderSide(color: t.line)),
    clipBehavior: Clip.antiAlias,
    child: SizedBox(
      height: 56,
      child: Row(
        children: [
          const SizedBox(width: SelaSpacing.md),
          SelaMascot(
            mood: widget.mood,
            size: SelaMascotSize.inline,
            animate: false,
          ),
          const SizedBox(width: SelaSpacing.sm),
          Expanded(
            child: TextField(
              key: const ValueKey('smartInputField'),
              controller: _controller,
              focusNode: _focus,
              textInputAction: TextInputAction.send,
              textCapitalization: TextCapitalization.sentences,
              onChanged: _onChanged,
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                hintText: l10n.inputHint,
                hintStyle: TextStyle(color: t.inkMuted),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                isDense: true,
              ),
            ),
          ),
          IconButton(
            key: const ValueKey('inputSend'),
            tooltip: l10n.inputSend,
            onPressed: _busy || _saving ? null : _submit,
            icon: Icon(Icons.arrow_upward_rounded, color: t.brand),
          ),
          const SizedBox(width: SelaSpacing.xs),
        ],
      ),
    ),
  );
}

/// What the wishlist editor starts from when "Edit" is tapped in the preview.
Item _wishDraft(ParseResult r, DateTime now) => Item(
  id: '',
  type: ItemType.someday,
  title: r.title,
  tags: r.tags,
  location: r.venue,
  estimateMinutes: r.estimateMinutes,
  createdAt: now,
  updatedAt: now,
  source: r.origin == ParseOrigin.ai ? ItemSource.ai : ItemSource.parser,
  wishKind: r.effectiveWishKind,
  priceMinor: r.wishPriceMinor,
  priceCurrency: r.wishPriceCurrency,
  link: r.link,
);

ItemType? _itemTypeOf(ParseType type) => switch (type) {
  ParseType.task => ItemType.task,
  ParseType.event => ItemType.event,
  ParseType.note => ItemType.note,
  ParseType.someday => ItemType.someday,
  _ => null,
};
