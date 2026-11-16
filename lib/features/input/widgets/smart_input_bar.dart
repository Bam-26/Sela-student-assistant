import 'dart:async';
import 'dart:math' as math;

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

/// The pinned "What's on your mind?" bar (SPEC F6): typing shows a live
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

  /// How long Sela winks after a save.
  static const winkFor = Duration(seconds: 2);

  @override
  ConsumerState<SmartInputBar> createState() => _SmartInputBarState();
}

class _SmartInputBarState extends ConsumerState<SmartInputBar>
    with WidgetsBindingObserver {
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
  bool _winking = false;
  Timer? _winkTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  /// The preview's height limit follows the keyboard.
  @override
  void didChangeMetrics() {
    if (_result != null) setState(() {});
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _debounce?.cancel();
    _winkTimer?.cancel();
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
    _winkTimer?.cancel();
    _winkTimer = Timer(SmartInputBar.winkFor, () {
      if (mounted) setState(() => _winking = false);
    });
    setState(() {
      _reset();
      _winking = true;
    });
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
    final screen = MediaQuery.sizeOf(context).height;
    final keyboard =
        View.of(context).viewInsets.bottom / View.of(context).devicePixelRatio;
    // The bar's own taps (send, chips, Save) keep the keyboard open.
    return TextFieldTapRegion(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (r != null)
            Padding(
              padding: const EdgeInsets.all(SelaSpacing.sm),
              // Scrolls instead of overflowing when the keyboard leaves
              // little room.
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: math.max(120, (screen - keyboard) * 0.5),
                ),
                child: SingleChildScrollView(
                  child: ParsePreviewCard(
                    text: _parsedText,
                    result: r,
                    today: today,
                    courses: courses,
                    mood: _busy || _saving ? SelaMood.thinking : widget.mood,
                    busy: _busy || _saving,
                    currency: currency,
                    now: ref.read(clockProvider).now(),
                    problem: _problem,
                    notUnderstood:
                        isNotUnderstood(r) && (_submitted || !aiUsable),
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
                ),
              ),
            ),
          // Flush with the navigation bar: one navy block under the page.
          ColoredBox(
            color: t.chrome,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                SelaSpacing.md,
                SelaSpacing.sm,
                SelaSpacing.md,
                SelaSpacing.xs,
              ),
              child: Row(
                children: [
                  Expanded(child: _field(t, l10n)),
                  const SizedBox(width: SelaSpacing.sm),
                  IconButton.filled(
                    key: const ValueKey('addButton'),
                    tooltip: l10n.actionAdd,
                    iconSize: 26,
                    style: IconButton.styleFrom(
                      backgroundColor: t.sunny,
                      foregroundColor: t.chrome,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(SelaRadii.input),
                      ),
                    ),
                    constraints: const BoxConstraints.tightFor(
                      width: 52,
                      height: 52,
                    ),
                    onPressed: widget.onManualAdd,
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Thinking while a line is parsed or saved, a wink right after a save.
  SelaMood get _fieldMood {
    if (_busy || _saving) return SelaMood.thinking;
    return _winking ? SelaMood.wink : widget.mood;
  }

  Widget _field(SelaTokens t, AppLocalizations l10n) => Material(
    key: const ValueKey('inputBar'),
    color: t.onChrome.withValues(alpha: 0.1),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(SelaRadii.input),
    ),
    clipBehavior: Clip.antiAlias,
    child: SizedBox(
      height: 52,
      child: Row(
        children: [
          const SizedBox(width: SelaSpacing.sm),
          SelaMascot(
            mood: _fieldMood,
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
              style: TextStyle(color: t.onChrome, fontSize: 15),
              cursorColor: t.sunny,
              decoration: InputDecoration(
                hintText: l10n.inputHint,
                hintStyle: TextStyle(color: t.chromeMuted, fontSize: 15),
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
            icon: Icon(Icons.arrow_upward, color: t.sunny),
          ),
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

// Money and class changes have no item editor.
ItemType? _itemTypeOf(ParseType type) => switch (type) {
  ParseType.task => ItemType.task,
  ParseType.event => ItemType.event,
  ParseType.note => ItemType.note,
  ParseType.someday => ItemType.someday,
  _ => null,
};
