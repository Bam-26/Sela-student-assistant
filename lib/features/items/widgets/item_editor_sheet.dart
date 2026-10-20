import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/editor_sheet.dart';
import '../../../core/widgets/pickers.dart';
import '../../../domain/engines/item_draft.dart';
import '../../../domain/engines/note_search.dart';
import '../../../domain/entities/item.dart';
import '../../../domain/entities/time_types.dart';
import '../providers.dart';

/// Opens the manual add sheet (or the edit sheet when [item] is given).
/// [type], [date], [startMinutes] and [endMinutes] preset a new item.
/// Returns the saved item, or null when cancelled.
Future<Item?> showItemEditor(
  BuildContext context, {
  Item? item,
  ItemType type = ItemType.task,
  LocalDate? date,
  int? startMinutes,
  int? endMinutes,
  String title = '',
  int? estimateMinutes,
  List<String> tags = const [],
}) => showEditorSheet<Item>(
  context,
  (_) => ItemEditorSheet(
    item: item,
    initial: item != null
        ? ItemDraft.fromItem(item)
        : ItemDraft(
            type: type,
            title: title,
            date: date,
            startMinutes: startMinutes,
            endMinutes: endMinutes,
            estimateMinutes: estimateMinutes,
            tags: tags,
          ),
  ),
);

/// Estimate choices (minutes; null = not sure).
const estimateChoices = <int?>[null, 15, 30, 60, 90, 120, 180];

class ItemEditorSheet extends ConsumerStatefulWidget {
  const ItemEditorSheet({super.key, required this.initial, this.item});

  final ItemDraft initial;
  final Item? item;

  @override
  ConsumerState<ItemEditorSheet> createState() => _ItemEditorSheetState();
}

class _ItemEditorSheetState extends ConsumerState<ItemEditorSheet> {
  late ItemType _type = widget.initial.type;
  late LocalDate? _date = widget.initial.date;
  late int? _start = widget.initial.startMinutes;
  late int? _end = widget.initial.endMinutes;
  late int? _estimate = widget.initial.estimateMinutes;
  late final _title = TextEditingController(text: widget.initial.title);
  late final _body = TextEditingController(text: widget.initial.body);
  late final _tags = TextEditingController(
    text: widget.initial.tags.join(', '),
  );
  bool _showErrors = false;

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    _tags.dispose();
    super.dispose();
  }

  bool get _usesDates => _type == ItemType.task || _type == ItemType.event;
  bool get _timed => _start != null;

  ItemDraft get _draft => ItemDraft(
    type: _type,
    title: _title.text,
    body: _body.text,
    date: _date,
    startMinutes: _start,
    endMinutes: _end,
    estimateMinutes: _estimate,
    tags: parseTags(_tags.text),
  );

  LocalDate get _today => LocalDate.fromDateTime(ref.read(clockProvider).now());

  void _applyTimed(bool on) {
    if (!on) {
      _start = null;
      _end = null;
      return;
    }
    final now = ref.read(clockProvider).now();
    _date ??= _today;
    _start = ((now.hour + 1) * 60).clamp(0, 23 * 60);
    _end = _start! + 60;
  }

  void _setType(ItemType type) => setState(() {
    _type = type;
    if (type == ItemType.event && !_timed) _applyTimed(true);
  });

  Future<void> _save() async {
    final draft = _draft;
    if (draft.validate() != null) {
      setState(() => _showErrors = true);
      return;
    }
    final navigator = Navigator.of(context);
    final saved = await ref
        .read(itemActionsProvider)
        .saveDraft(draft, existing: widget.item);
    if (navigator.mounted) navigator.pop(saved);
  }

  String? _errorText(AppLocalizations l10n, DraftError? e) => switch (e) {
    null || DraftError.titleRequired => null,
    DraftError.eventNeedsTime => l10n.errorEventNeedsTime,
    DraftError.endBeforeStart => l10n.errorEndBeforeStart,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final error = _showErrors ? _draft.validate() : null;
    return EditorSheet(
      title: widget.item == null ? l10n.itemAddTitle : l10n.itemEditTitle,
      error: _errorText(l10n, error),
      onSave: _save,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SegmentedButton<ItemType>(
            key: const ValueKey('itemType'),
            showSelectedIcon: false,
            segments: [
              for (final t in ItemType.values)
                ButtonSegment(
                  value: t,
                  label: Text(
                    itemTypeLabel(l10n, t),
                    key: ValueKey('itemType-${t.name}'),
                  ),
                ),
            ],
            selected: {_type},
            onSelectionChanged: (s) => _setType(s.first),
          ),
        ),
        const SizedBox(height: SelaSpacing.lg),
        TextField(
          key: const ValueKey('itemTitle'),
          controller: _title,
          autofocus: widget.item == null,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: l10n.labelTitle,
            errorText: error == DraftError.titleRequired
                ? l10n.errorRequired
                : null,
          ),
          onSubmitted: (_) => _save(),
        ),
        if (_type == ItemType.note) ...[
          const SizedBox(height: SelaSpacing.md),
          TextField(
            key: const ValueKey('itemBody'),
            controller: _body,
            minLines: 3,
            maxLines: 8,
            decoration: InputDecoration(labelText: l10n.labelBody),
          ),
        ],
        if (_usesDates) ..._dateFields(l10n),
        if (_type == ItemType.task || _type == ItemType.someday) ...[
          const SizedBox(height: SelaSpacing.md),
          Text(
            l10n.labelEstimate,
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: SelaSpacing.sm),
          Wrap(
            spacing: SelaSpacing.sm,
            runSpacing: SelaSpacing.sm,
            children: [
              for (final m in estimateChoices)
                ChoiceChip(
                  key: ValueKey('estimate-$m'),
                  label: Text(
                    m == null ? l10n.estimateNone : Fmt.duration(l10n, m),
                  ),
                  selected: _estimate == m,
                  onSelected: (_) => setState(() => _estimate = m),
                ),
            ],
          ),
        ],
        const SizedBox(height: SelaSpacing.md),
        TextField(
          key: const ValueKey('itemTags'),
          controller: _tags,
          decoration: InputDecoration(
            labelText: l10n.labelTags,
            hintText: l10n.labelTagsHint,
          ),
        ),
      ],
    );
  }

  List<Widget> _dateFields(AppLocalizations l10n) {
    final date = _date;
    final start = _start;
    return [
      const SizedBox(height: SelaSpacing.sm),
      ListTile(
        key: const ValueKey('itemDate'),
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.event_outlined),
        title: Text(l10n.labelDate),
        subtitle: Text(
          date == null ? l10n.labelNoDate : Fmt.date(context, date),
        ),
        trailing: date == null || _type == ItemType.event
            ? null
            : IconButton(
                tooltip: l10n.labelClearDate,
                icon: const Icon(Icons.close),
                onPressed: () => setState(() {
                  _date = null;
                  _applyTimed(false);
                }),
              ),
        onTap: _pickDate,
      ),
      if (_type == ItemType.task)
        SwitchListTile(
          key: const ValueKey('itemTimed'),
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.labelSetTime),
          value: _timed,
          onChanged: (on) => setState(() => _applyTimed(on)),
        ),
      if (start != null) ...[
        TimeOfDayTile(
          label: l10n.labelStart,
          minutes: start,
          onChanged: (m) => setState(() {
            final length = (_end ?? start + 60) - start;
            _start = m;
            _end = (m + (length > 0 ? length : 60)).clamp(0, 24 * 60);
          }),
        ),
        TimeOfDayTile(
          label: l10n.labelEnd,
          icon: Icons.schedule_outlined,
          minutes: _end ?? start + 60,
          onChanged: (m) => setState(() => _end = m),
        ),
      ],
    ];
  }

  Future<void> _pickDate() async {
    final initial = (_date ?? _today).toDateTime();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(initial.year - 2),
      lastDate: DateTime(initial.year + 3),
    );
    if (picked != null) {
      setState(() => _date = LocalDate.fromDateTime(picked));
    }
  }
}

String itemTypeLabel(AppLocalizations l10n, ItemType type) => switch (type) {
  ItemType.task => l10n.typeTask,
  ItemType.event => l10n.typeEvent,
  ItemType.note => l10n.typeNote,
  ItemType.someday => l10n.typeSomeday,
};

IconData itemTypeIcon(ItemType type) => switch (type) {
  ItemType.task => Icons.check_circle_outline,
  ItemType.event => Icons.event_outlined,
  ItemType.note => Icons.sticky_note_2_outlined,
  ItemType.someday => Icons.bookmark_border,
};
