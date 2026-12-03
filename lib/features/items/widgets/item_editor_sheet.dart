import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/editor_sheet.dart';
import '../../../core/widgets/pickers.dart';
import '../../../core/widgets/sela_date_picker.dart';
import '../../../domain/engines/item_draft.dart';
import '../../../domain/engines/note_search.dart';
import '../../../domain/entities/item.dart';
import '../../../domain/entities/task_repeat.dart';
import '../../../domain/entities/time_types.dart';
import '../../../domain/entities/work_session.dart';
import '../providers.dart';
import '../work_session_actions.dart';
import 'item_feedback.dart';
import 'repeat_sheet.dart';
import 'repeat_summary.dart';
import 'work_session_sheet.dart';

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
  List<String> tags = const [],
  String? courseId,
  String? location,
  TaskRepeat? repeat,
  int? dueMinutes,
}) async {
  final occurrenceDate = item?.type == ItemType.event && item?.startAt != null
      ? LocalDate.fromDateTime(item!.startAt!)
      : null;
  if (item?.type == ItemType.event && item?.repeat != null) {
    item =
        await ProviderScope.containerOf(context)
            .read(itemRepositoryProvider)
            .getById(item!.id) ??
        item;
    if (!context.mounted) return null;
  }
  return showEditorSheet<Item>(
    context,
    (_) => ItemEditorSheet(
      item: item,
      occurrenceDate: occurrenceDate,
      initial: item != null
          ? ItemDraft.fromItem(item)
          : ItemDraft(
              type: type,
              title: title,
              date: type == ItemType.task && startMinutes != null ? null : date,
              startMinutes: type == ItemType.task ? null : startMinutes,
              endMinutes: type == ItemType.task ? null : endMinutes,
              workSessions:
                  type == ItemType.task && startMinutes != null && date != null
                  ? [
                      WorkSession(
                        id: ProviderScope.containerOf(context)
                            .read(idGeneratorProvider)(),
                        startAt: date.toDateTime(startMinutes),
                        endAt: date.toDateTime(endMinutes ?? startMinutes + 60),
                      ),
                    ]
                  : const [],
              tags: tags,
              courseId: courseId,
              location: location,
              repeat: repeat,
              dueMinutes: dueMinutes,
            ),
    ),
  );
}

class ItemEditorSheet extends ConsumerStatefulWidget {
  const ItemEditorSheet({
    super.key,
    required this.initial,
    this.item,
    this.occurrenceDate,
  });

  final ItemDraft initial;
  final Item? item;
  final LocalDate? occurrenceDate;

  @override
  ConsumerState<ItemEditorSheet> createState() => _ItemEditorSheetState();
}

class _ItemEditorSheetState extends ConsumerState<ItemEditorSheet> {
  late ItemType _type = widget.initial.type;
  late LocalDate? _date = widget.initial.date;
  late int? _start = widget.initial.startMinutes;
  late int? _end = widget.initial.endMinutes;
  late final _title = TextEditingController(text: widget.initial.title);
  late final _body = TextEditingController(text: widget.initial.body);
  late final _tags = TextEditingController(
    text: widget.initial.tags.join(', '),
  );
  late int? _dueMinutes = widget.initial.dueMinutes == 1439
      ? null
      : widget.initial.dueMinutes;
  late List<WorkSession> _sessions = [...?widget.initial.workSessions];
  bool get _idn => Localizations.localeOf(context).languageCode == 'id';
  String tr(String en, String id) => _idn ? id : en;
  bool _showErrors = false;
  bool _saving = false;
  bool _confirmedWorkWarnings = false;
  bool _dateEdited = false;
  String? _saveError;
  late TaskRepeat? _repeat = widget.initial.repeat;
  late LocalDate? _scheduledDate = widget.initial.scheduledDate;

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
    startMinutes: _type == ItemType.task ? null : _start,
    endMinutes: _type == ItemType.task ? null : _end,
    tags: parseTags(_tags.text),
    repeat: _usesDates ? _repeat : null,
    scheduledDate: _scheduledDate,
    courseId: widget.initial.courseId,
    location: widget.initial.location,
    dueMinutes: _dueMinutes ?? 1439,
    workSessions: _sessions,
    dueDateEdited: _dateEdited,
  );

  LocalDate get _today => LocalDate.fromDateTime(ref.read(clockProvider).now());
  LocalDate get _repeatFirstDate =>
      !_dateEdited && _repeat == null && widget.item?.dueAt != null
      ? LocalDate.fromDateTime(widget.item!.dueAt!)
      : _date ?? _today;

  void _applyTimed(bool on) {
    if (!on) {
      _start = null;
      _end = null;
      _scheduledDate = null;
      return;
    }
    final now = ref.read(clockProvider).now();
    _date ??= _today;
    _scheduledDate ??= _date;
    _start = ((now.hour + 1) * 60).clamp(0, 23 * 60);
    _end = _start! + 60;
  }

  void _setType(ItemType type) => setState(() {
    if (type == ItemType.event &&
        _type == ItemType.task &&
        _sessions.length > 1) {
      _saveError = tr(
        'Keep one work session before converting this task to an event.',
        'Sisakan satu sesi pengerjaan sebelum mengubah tugas menjadi event.',
      );
      return;
    }
    if (type != _type) {
      _repeat = null;
      if (type == ItemType.event &&
          _type == ItemType.task &&
          _sessions.isNotEmpty) {
        final session = _sessions.first;
        _date = LocalDate.fromDateTime(session.startAt);
        _scheduledDate = _date;
        _start = MinutesOfDay.fromDateTime(session.startAt);
        _end =
            LocalDate.fromDateTime(session.endAt).differenceInDays(_date!) *
                1440 +
            MinutesOfDay.fromDateTime(session.endAt);
      }
    }
    _saveError = null;
    _type = type;
    if (type == ItemType.event && !_timed) _applyTimed(true);
  });

  Future<void> _save() async {
    if (_saving) return;
    final draft = _draft;
    if (draft.validate() != null) {
      setState(() => _showErrors = true);
      return;
    }
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    final actions = ref.read(itemActionsProvider);
    setState(() {
      _saving = true;
      _saveError = null;
    });
    try {
      final saved = await actions.saveDraft(
        draft,
        existing: widget.item,
        allowWorkWarnings: _confirmedWorkWarnings,
      );
      if (mounted && ModalRoute.isCurrentOf(context) == true) {
        navigator.pop(saved);
        showItemSaved(messenger, actions, l10n, saved, previous: widget.item);
      }
    } on WorkSessionWarning catch (warning) {
      if (mounted) {
        setState(() {
          _saving = false;
          _confirmedWorkWarnings = true;
          _saveError = [
            if (warning.conflict)
              tr(
                'A work session overlaps another schedule.',
                'Sesi pengerjaan bentrok dengan jadwal lain.',
              ),
            if (warning.afterDeadline)
              tr(
                'A work session ends after the deadline.',
                'Sesi pengerjaan berakhir setelah deadline.',
              ),
            tr(
              'Save again to keep this plan.',
              'Simpan lagi untuk memakai rencana ini.',
            ),
          ].join(' ');
        });
      }
    } on Object {
      if (mounted) {
        setState(() {
          _saving = false;
          _saveError = AppLocalizations.of(context).itemSaveFailed;
        });
      }
    }
  }

  String? _errorText(AppLocalizations l10n, DraftError? e) => switch (e) {
    null || DraftError.titleRequired => null,
    DraftError.eventNeedsTime => l10n.errorEventNeedsTime,
    DraftError.endBeforeStart => l10n.errorEndBeforeStart,
    DraftError.repeatNeedsDate => l10n.repeatNeedsDate,
    DraftError.repeatInvalid => l10n.repeatInvalid,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final error = _showErrors ? _draft.validate() : null;
    return EditorSheet(
      title: widget.item == null ? l10n.itemAddTitle : l10n.itemEditTitle,
      error: _saveError ?? _errorText(l10n, error),
      onSave: _saving ? null : _save,
      leadingAction: widget.item != null
          ? DeleteStampButton(
              onPressed: _saving
                  ? null
                  : () async {
                      final navigator = Navigator.of(context);
                      final deleted = await deleteItemWithUndo(
                        context,
                        ref,
                        widget.item!,
                        occurrenceDate: widget.occurrenceDate,
                      );
                      if (deleted && navigator.mounted) navigator.pop();
                    },
            )
          : null,
      children: [
        if (widget.item?.repeat != null)
          Padding(
            padding: const EdgeInsets.only(bottom: SelaSpacing.md),
            child: Text(l10n.repeatScope),
          ),
        SegmentedButton<ItemType>(
          key: const ValueKey('itemType'),
          expandedInsets: EdgeInsets.zero,
          showSelectedIcon: false,
          style: SegmentedButton.styleFrom(
            minimumSize: const Size(0, 44),
            padding: const EdgeInsets.symmetric(horizontal: 4),
          ),
          segments: [
            for (final t in ItemType.values)
              ButtonSegment(
                value: t,
                label: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    itemTypeLabel(l10n, t),
                    key: ValueKey('itemType-${t.name}'),
                  ),
                ),
              ),
          ],
          selected: {_type},
          onSelectionChanged: (s) => _setType(s.first),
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
        if (_type == ItemType.task)
          ..._deadlineFields(l10n)
        else if (_usesDates)
          ..._dateFields(l10n),
        if (_usesDates)
          ListTile(
            key: const ValueKey('itemRepeat'),
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.repeat),
            title: Text(l10n.repeatLabel),
            subtitle: Text(repeatSummary(context, _repeat)),
            trailing: const Icon(Icons.chevron_right),
            onTap: _saving
                ? null
                : () async {
                    final picked = await showRepeatSheet(
                      context,
                      firstDate: _repeatFirstDate,
                      initial: _repeat,
                    );
                    if (picked != null && mounted) {
                      setState(() {
                        final first = _repeatFirstDate;
                        _repeat = picked.rule;
                        if (_repeat != null) {
                          _date = _repeat!.onOrAfter(first);
                        }
                        if (_type == ItemType.event &&
                            _repeat == null &&
                            _scheduledDate != null) {
                          _date = _scheduledDate;
                        }
                      });
                    }
                  },
          ),
        const SizedBox(height: SelaSpacing.md),
        TextField(
          key: const ValueKey('itemTags'),
          controller: _tags,
          decoration: InputDecoration(
            labelText: l10n.labelTags,
            hintText: l10n.labelTagsHint,
          ),
        ),
        if (_type == ItemType.task) ...[
          const SizedBox(height: 20),
          Text(
            tr('WORK SESSIONS', 'SESI PENGERJAAN'),
            style: SelaType.display(
              13,
              color: SelaTokens.of(context).inkMuted,
              weight: FontWeight.w500,
              tracking: 1.5,
            ),
          ),
          if (_sessions.isEmpty) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  Icons.schedule_outlined,
                  size: 20,
                  color: SelaTokens.of(context).inkMuted,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    tr('No work sessions yet', 'Belum ada sesi pengerjaan'),
                    style: TextStyle(
                      color: SelaTokens.of(context).inkMuted,
                      fontSize: 15,
                    ),
                  ),
                ),
              ],
            ),
          ],
          for (final session in _sessions)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                '${Fmt.date(context, LocalDate.fromDateTime(session.startAt))} · ${MinutesOfDay.format(MinutesOfDay.fromDateTime(session.startAt))}',
              ),
              subtitle: Text(
                '${MinutesOfDay.format(MinutesOfDay.fromDateTime(session.startAt))}–${MinutesOfDay.format(MinutesOfDay.fromDateTime(session.endAt))} · ${session.endAt.difference(session.startAt).inMinutes} min${session.done ? ' · Done' : ''}',
              ),
              onTap: () => _editSession(session),
              trailing: IconButton(
                tooltip: tr('Remove session', 'Hapus sesi'),
                onPressed: () => setState(
                  () => _sessions.removeWhere((s) => s.id == session.id),
                ),
                icon: const Icon(Icons.close),
              ),
            ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              key: const ValueKey('scheduleWork'),
              onPressed: _saving ? null : () => _editSession(),
              icon: const Icon(Icons.event_available_outlined, size: 20),
              label: Text(
                tr('SCHEDULE WORK', 'JADWALKAN PENGERJAAN'),
                style: SelaType.display(18, color: SelaTokens.of(context).ink),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: SelaTokens.of(context).ink,
                minimumSize: const Size(0, 54),
                side: BorderSide(color: SelaTokens.of(context).ink),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(2),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _editSession([WorkSession? session]) async {
    final task = _draft.toItem(
      id: widget.item?.id ?? 'draft-task',
      now: ref.read(clockProvider).now(),
      existing: widget.item,
    );
    if (task.title.isEmpty) {
      setState(() => _showErrors = true);
      return;
    }
    final picked = await showWorkSessionEditor(
      context,
      task: task,
      session: session,
      persist: false,
      date: _today,
    );
    if (picked != null && mounted) {
      setState(() {
        _confirmedWorkWarnings = false;
        _sessions = [
          for (final old in _sessions)
            if (old.id != picked.id) old,
          picked,
        ];
      });
    }
  }

  List<Widget> _deadlineFields(AppLocalizations l10n) => [
    const SizedBox(height: 8),
    ListTile(
      key: const ValueKey('itemDate'),
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.event_outlined),
      title: const Text('Deadline'),
      subtitle: Text(
        _date == null ? l10n.labelNoDate : Fmt.date(context, _date!),
      ),
      onTap: _pickDate,
      trailing: _date == null
          ? null
          : IconButton(
              tooltip: l10n.labelClearDate,
              icon: const Icon(Icons.close),
              onPressed: () => setState(() {
                _date = null;
                _dueMinutes = null;
                _dateEdited = true;
              }),
            ),
    ),
    ListTile(
      key: const ValueKey('taskDeadlineTime'),
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.schedule_outlined),
      title: Text(tr('Deadline time', 'Jam deadline')),
      subtitle: Text(
        _dueMinutes == null
            ? tr('Optional · end of day', 'Opsional · akhir hari')
            : MinutesOfDay.format(_dueMinutes!),
      ),
      trailing: _dueMinutes == null
          ? null
          : IconButton(
              tooltip: tr('Clear time', 'Hapus jam'),
              icon: const Icon(Icons.close),
              onPressed: () => setState(() => _dueMinutes = null),
            ),
      onTap: () async {
        final picked = await askTime24h(
          context,
          _dueMinutes ?? 17 * 60,
          title: tr('Deadline time', 'Jam deadline'),
        );
        if (picked != null && mounted) {
          setState(() {
            _dueMinutes = picked;
            _date ??= _today;
          });
        }
      },
    ),
  ];

  List<Widget> _dateFields(AppLocalizations l10n) {
    final date = _date;
    final start = _start;
    return [
      const SizedBox(height: SelaSpacing.sm),
      ListTile(
        key: const ValueKey('itemDate'),
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.event_outlined),
        title: Text(
          _type == ItemType.task && _repeat != null
              ? l10n.previewFieldDue
              : l10n.labelDate,
        ),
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
                  _dateEdited = true;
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
        if (_type == ItemType.task && _repeat != null)
          ListTile(
            key: const ValueKey('itemScheduledDate'),
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.calendar_today_outlined),
            title: Text(l10n.repeatScheduleDate),
            subtitle: Text(
              Fmt.date(context, _scheduledDate ?? _date ?? _today),
            ),
            onTap: () async {
              final initial = (_scheduledDate ?? _date ?? _today).toDateTime();
              final picked = await showSelaDatePicker(
                context: context,
                initialDate: initial,
                firstDate: DateTime(initial.year - 2),
                lastDate: DateTime(initial.year + 3),
              );
              if (picked != null && mounted) {
                setState(() => _scheduledDate = LocalDate.fromDateTime(picked));
              }
            },
          ),
        TimeOfDayTile(
          label: l10n.labelStart,
          minutes: start,
          onChanged: (m) => setState(() {
            final length = (_end ?? start + 60) - start;
            _start = m;
            _end = m + (length > 0 ? length : 60);
          }),
        ),
        TimeOfDayTile(
          label: l10n.labelEnd,
          icon: Icons.schedule_outlined,
          minutes: (_end ?? start + 60) % 1440,
          onChanged: (m) =>
              setState(() => _end = ((_end ?? start + 60) ~/ 1440) * 1440 + m),
        ),
        ListTile(
          key: const ValueKey('itemEndDate'),
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.labelEndDate),
          subtitle: Text(
            Fmt.date(
              context,
              (_scheduledDate ?? _date ?? _today).addDays(
                (_end ?? start + 60) ~/ 1440,
              ),
            ),
          ),
          onTap: () async {
            final first = _scheduledDate ?? _date ?? _today;
            final initial = first.addDays((_end ?? start + 60) ~/ 1440);
            final picked = await showSelaDatePicker(
              context: context,
              initialDate: initial.toDateTime(),
              firstDate: first.toDateTime(),
              lastDate: DateTime(initial.year + 3),
            );
            if (picked != null && mounted) {
              setState(
                () => _end =
                    LocalDate.fromDateTime(picked).differenceInDays(first) *
                        1440 +
                    (_end ?? start + 60) % 1440,
              );
            }
          },
        ),
      ],
    ];
  }

  Future<void> _pickDate() async {
    final initial = (_date ?? _today).toDateTime();
    final picked = await showSelaDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(initial.year - 2),
      lastDate: DateTime(initial.year + 3),
    );
    if (picked != null) {
      if (!mounted) return;
      setState(() {
        _date = LocalDate.fromDateTime(picked);
        _dateEdited = true;
        if (_repeat != null) {
          _repeat = _repeat!.reanchor(_date!);
          _date = _repeat!.onOrAfter(_date!) ?? _date;
        } else if (_timed) {
          _scheduledDate = _date;
        }
      });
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
