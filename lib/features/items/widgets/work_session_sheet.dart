import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/editor_sheet.dart';
import '../../../core/widgets/pickers.dart';
import '../../../core/widgets/sela_date_picker.dart';
import '../../../core/widgets/stempel.dart';
import '../../../domain/entities/item.dart';
import '../../../domain/entities/time_types.dart';
import '../../../domain/entities/work_session.dart';
import '../work_session_actions.dart';

Future<WorkSession?> showWorkSessionEditor(
  BuildContext context, {
  required Item task,
  WorkSession? session,
  LocalDate? date,
  int? startMinutes,
  int durationMinutes = 60,
  bool persist = true,
}) => showEditorSheet<WorkSession>(
  context,
  (_) => _WorkSessionSheet(
    task: task,
    session: session,
    date: date,
    startMinutes: startMinutes,
    durationMinutes: durationMinutes,
    persist: persist,
  ),
);

class _WorkSessionSheet extends ConsumerStatefulWidget {
  const _WorkSessionSheet({
    required this.task,
    this.session,
    this.date,
    this.startMinutes,
    required this.durationMinutes,
    required this.persist,
  });
  final Item task;
  final WorkSession? session;
  final LocalDate? date;
  final int? startMinutes;
  final int durationMinutes;
  final bool persist;
  @override
  ConsumerState<_WorkSessionSheet> createState() => _WorkSessionSheetState();
}

class _WorkSessionSheetState extends ConsumerState<_WorkSessionSheet> {
  late LocalDate _date = widget.session == null
      ? widget.date ?? LocalDate.fromDateTime(ref.read(clockProvider).now())
      : LocalDate.fromDateTime(widget.session!.startAt);
  late int _start = widget.session == null
      ? widget.startMinutes ??
            ((ref.read(clockProvider).now().hour + 1) * 60).clamp(0, 1380)
      : MinutesOfDay.fromDateTime(widget.session!.startAt);
  late int _duration =
      widget.session?.endAt.difference(widget.session!.startAt).inMinutes ??
      widget.durationMinutes;
  late final _hours = TextEditingController(text: '${_duration ~/ 60}');
  late final _minutes = TextEditingController(text: '${_duration % 60}');
  late final _id = widget.session?.id ?? ref.read(idGeneratorProvider)();
  late bool _custom = ![60, 120, 180].contains(_duration);
  bool _saving = false, _warned = false;
  String? _error;
  bool get _idn => Localizations.localeOf(context).languageCode == 'id';
  String tr(String en, String id) => _idn ? id : en;
  @override
  void dispose() {
    _hours.dispose();
    _minutes.dispose();
    super.dispose();
  }

  WorkSession get _session => WorkSession(
    id: _id,
    startAt: _date.toDateTime(_start),
    endAt: _date
        .toDateTime(_start)
        .add(Duration(minutes: _duration.clamp(0, 1440))),
    done: widget.session?.done ?? false,
  );
  void _changed() {
    _warned = false;
    _error = null;
  }

  Future<void> _save() async {
    if (_saving) return;
    if (_custom) {
      final h = int.tryParse(_hours.text), m = int.tryParse(_minutes.text);
      if (h == null || m == null || h < 0 || m < 0 || m > 59) {
        setState(
          () => _error = tr(
            'Enter valid hours and minutes.',
            'Isi jam dan menit yang valid.',
          ),
        );
        return;
      }
      _duration = h * 60 + m;
    }
    if (_duration <= 0 || _duration > 1440) {
      setState(
        () => _error = tr(
          'Use a duration of 1 minute to 24 hours.',
          'Durasi harus 1 menit sampai 24 jam.',
        ),
      );
      return;
    }
    final session = _session;
    setState(() => _saving = true);
    try {
      if (widget.persist) {
        await ref
            .read(workSessionActionsProvider)
            .save(widget.task, session, allowWarnings: _warned);
      } else if (!_warned) {
        await ref
            .read(workSessionActionsProvider)
            .checkSession(widget.task, session);
      }
      if (mounted) Navigator.pop(context, session);
    } on WorkSessionWarning catch (w) {
      if (mounted) {
        setState(() {
          _warned = true;
          _saving = false;
          _error = [
            if (w.conflict)
              tr(
                'This overlaps another schedule.',
                'Sesi ini bentrok dengan jadwal lain.',
              ),
            if (w.afterDeadline)
              tr(
                'This ends after the deadline.',
                'Sesi ini berakhir setelah deadline.',
              ),
            tr(
              'Save again to schedule anyway.',
              'Simpan lagi jika tetap ingin menjadwalkan.',
            ),
          ].join(' ');
        });
      }
    } on Object {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = tr(
            'Could not save. Reopen the task and try again.',
            'Gagal menyimpan. Buka ulang tugas dan coba lagi.',
          );
        });
      }
    }
  }

  Widget _durationField(
    SelaTokens t, {
    required String keyName,
    required String label,
    required TextEditingController controller,
  }) => TextField(
    key: ValueKey(keyName),
    controller: controller,
    keyboardType: TextInputType.number,
    style: SelaType.display(24, color: t.ink),
    inputFormatters: [
      FilteringTextInputFormatter.digitsOnly,
      LengthLimitingTextInputFormatter(2),
    ],
    decoration: InputDecoration(
      labelText: label,
      floatingLabelBehavior: FloatingLabelBehavior.always,
      floatingLabelStyle: TextStyle(color: t.inkMuted, fontSize: 13),
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: t.line),
        borderRadius: BorderRadius.circular(2),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: t.ink),
        borderRadius: BorderRadius.circular(2),
      ),
    ),
    onChanged: (_) => setState(() {
      _duration =
          (int.tryParse(_hours.text) ?? 0) * 60 +
          (int.tryParse(_minutes.text) ?? 0);
      _changed();
    }),
  );

  @override
  Widget build(BuildContext context) {
    final t = SelaTokens.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final end = _session.endAt;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        child: Material(
          color: t.surface,
          shape: RoundedRectangleBorder(
            side: BorderSide(color: t.ink),
            borderRadius: BorderRadius.circular(4),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                color: t.brand,
                padding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        tr('WORK SESSION', 'SESI PENGERJAAN'),
                        style: SelaType.display(23, color: t.onBrand),
                      ),
                    ),
                    IconButton(
                      tooltip: tr('Close', 'Tutup'),
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(Icons.close, color: t.onBrand),
                    ),
                  ],
                ),
              ),
              const DashedLine(),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      widget.task.title,
                      style: SelaType.display(25, color: t.ink),
                    ),
                    if (widget.task.dueAt case final due?) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            Icons.outlined_flag,
                            size: 18,
                            color: t.inkMuted,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Deadline · ${DateFormat('EEE, d MMM', locale).format(due)} · ${MinutesOfDay.format(MinutesOfDay.fromDateTime(due))}',
                              style: TextStyle(color: t.inkMuted, fontSize: 14),
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 20),
                    const DashedLine(),
                    const SizedBox(height: 16),
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(right: 12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    tr('WORK DATE', 'TANGGAL PENGERJAAN'),
                                    style: SelaType.display(
                                      13,
                                      color: t.inkMuted,
                                      tracking: 1,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  InkWell(
                                    key: const ValueKey('workDate'),
                                    onTap: () async {
                                      final picked = await showSelaDatePicker(
                                        context: context,
                                        initialDate: _date.toDateTime(),
                                        firstDate: DateTime(_date.year - 2),
                                        lastDate: DateTime(_date.year + 3),
                                        currentDate: ref
                                            .read(clockProvider)
                                            .now(),
                                      );
                                      if (picked != null && mounted)
                                        setState(() {
                                          _date = LocalDate.fromDateTime(
                                            picked,
                                          );
                                          _changed();
                                        });
                                    },
                                    child: SizedBox(
                                      height: 52,
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: FittedBox(
                                              fit: BoxFit.scaleDown,
                                              alignment: AlignmentDirectional
                                                  .centerStart,
                                              child: Text(
                                                DateFormat(
                                                  'EEE, d MMM',
                                                  locale,
                                                ).format(_date.toDateTime()),
                                                style: SelaType.display(
                                                  32,
                                                  color: t.ink,
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          const Icon(
                                            Icons.chevron_right,
                                            size: 18,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 1,
                            child: CustomPaint(
                              painter: PerforationPainter(
                                color: t.line,
                                vertical: true,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(left: 16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    tr('START TIME', 'WAKTU MULAI'),
                                    style: SelaType.display(
                                      13,
                                      color: t.inkMuted,
                                      tracking: 1,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  InkWell(
                                    key: const ValueKey('workStartTime'),
                                    onTap: () async {
                                      final picked = await askTime24h(
                                        context,
                                        _start,
                                        title: tr('Start time', 'Waktu mulai'),
                                      );
                                      if (picked != null && mounted)
                                        setState(() {
                                          _start = picked;
                                          _changed();
                                        });
                                    },
                                    child: SizedBox(
                                      height: 52,
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.schedule_outlined,
                                            size: 20,
                                            color: t.ink,
                                          ),
                                          const SizedBox(width: 8),
                                          Flexible(
                                            child: FittedBox(
                                              fit: BoxFit.scaleDown,
                                              alignment: AlignmentDirectional
                                                  .centerStart,
                                              child: Text(
                                                MinutesOfDay.format(_start),
                                                style: SelaType.display(
                                                  34,
                                                  color: t.ink,
                                                ),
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
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      tr('HOW LONG?', 'BERAPA LAMA?'),
                      style: SelaType.display(
                        14,
                        color: t.inkMuted,
                        tracking: 1,
                      ),
                    ),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final hours in [1, 2, 3])
                          ChoiceChip(
                            label: Text('$hours h'),
                            selected: !_custom && _duration == hours * 60,
                            onSelected: (_) => setState(() {
                              _custom = false;
                              _duration = hours * 60;
                              _changed();
                            }),
                          ),
                        ChoiceChip(
                          key: const ValueKey('workCustomDuration'),
                          label: Text(tr('Custom', 'Isi sendiri')),
                          selected: _custom,
                          onSelected: (_) => setState(() {
                            _custom = true;
                            _changed();
                          }),
                        ),
                      ],
                    ),
                    if (_custom)
                      Padding(
                        padding: const EdgeInsets.only(top: 16),
                        child: Row(
                          children: [
                            Expanded(
                              child: _durationField(
                                t,
                                keyName: 'workHours',
                                label: tr('Hours', 'Jam'),
                                controller: _hours,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                              ),
                              child: Text(
                                ':',
                                style: SelaType.display(26, color: t.ink),
                              ),
                            ),
                            Expanded(
                              child: _durationField(
                                t,
                                keyName: 'workMinutes',
                                label: tr('Minutes', 'Menit'),
                                controller: _minutes,
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 16),
                    Divider(color: t.line, height: 1),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            tr('Ends at', 'Selesai pada'),
                            style: TextStyle(color: t.inkMuted, fontSize: 15),
                          ),
                        ),
                        Text(
                          MinutesOfDay.format(MinutesOfDay.fromDateTime(end)),
                          style: SelaType.display(34, color: t.ink),
                        ),
                      ],
                    ),
                    if (LocalDate.fromDateTime(end) != _date)
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: Text(
                          DateFormat('EEE, d MMM', locale).format(end),
                          style: TextStyle(color: t.inkMuted, fontSize: 12),
                        ),
                      ),
                    if (_error != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text(_error!, style: TextStyle(color: t.danger)),
                      ),
                    if (widget.session != null && widget.persist)
                      Wrap(
                        spacing: 12,
                        children: [
                          TextButton.icon(
                            onPressed: _saving
                                ? null
                                : () async {
                                    setState(() => _saving = true);
                                    try {
                                      await ref
                                          .read(workSessionActionsProvider)
                                          .save(
                                            widget.task,
                                            widget.session!.copyWith(
                                              done: !widget.session!.done,
                                            ),
                                            allowWarnings: true,
                                          );
                                      if (context.mounted) {
                                        Navigator.pop(context);
                                      }
                                    } on Object {
                                      if (mounted) {
                                        setState(() {
                                          _saving = false;
                                          _error = tr(
                                            'Task changed. Reopen it.',
                                            'Tugas berubah. Buka ulang.',
                                          );
                                        });
                                      }
                                    }
                                  },
                            icon: const Icon(Icons.check),
                            label: Text(
                              widget.session!.done
                                  ? tr('Reopen session', 'Buka kembali sesi')
                                  : tr('Finish session', 'Selesaikan sesi'),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: _saving
                                ? null
                                : () async {
                                    setState(() => _saving = true);
                                    try {
                                      await ref
                                          .read(workSessionActionsProvider)
                                          .remove(widget.task, _id);
                                      if (context.mounted) {
                                        Navigator.pop(context);
                                      }
                                    } on Object {
                                      if (mounted) {
                                        setState(() {
                                          _saving = false;
                                          _error = tr(
                                            'Task changed. Reopen it.',
                                            'Tugas berubah. Buka ulang.',
                                          );
                                        });
                                      }
                                    }
                                  },
                            icon: const Icon(Icons.delete_outline),
                            label: Text(tr('Delete session', 'Hapus sesi')),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              const DashedLine(),
              ColoredBox(
                color: t.surfaceAlt,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _saving
                              ? null
                              : () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 50),
                            side: BorderSide(color: t.ink),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          child: Text(
                            tr('CANCEL', 'BATAL'),
                            style: SelaType.display(18, color: t.ink),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          key: const ValueKey('workSave'),
                          onPressed: _saving ? null : _save,
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 50),
                            backgroundColor: t.brand,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    tr('SAVE SESSION', 'SIMPAN SESI'),
                                    style: SelaType.display(
                                      18,
                                      color: t.onBrand,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Icon(Icons.check, size: 18, color: t.onBrand),
                            ],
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
      ),
    );
  }
}
