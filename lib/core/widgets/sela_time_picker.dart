import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../domain/entities/time_types.dart';
import '../l10n/app_localizations.dart';
import '../theme/tokens.dart';
import 'stempel.dart';

typedef SelaTimeChoice = ({int? start, int? end});

/// Shared digital Stempel picker. Null means dismissal; a null start means
/// the explicit skip action. End offsets retain an overnight range.
Future<SelaTimeChoice?> showSelaTimePicker({
  required BuildContext context,
  required int initialMinutes,
  String? title,
  String? helpText,
  bool range = false,
  int? initialEnd,
  String? skipText,
}) => showDialog<SelaTimeChoice>(
  context: context,
  barrierDismissible: skipText == null,
  builder: (_) => _TimeDialog(
    initialMinutes: initialMinutes,
    title: title,
    helpText: helpText,
    range: range,
    initialEnd: initialEnd,
    skipText: skipText,
  ),
);

class _TimeDialog extends StatefulWidget {
  const _TimeDialog({
    required this.initialMinutes,
    this.title,
    this.helpText,
    required this.range,
    this.initialEnd,
    this.skipText,
  });
  final int initialMinutes;
  final String? title, skipText, helpText;
  final bool range;
  final int? initialEnd;

  @override
  State<_TimeDialog> createState() => _TimeDialogState();
}

class _TimeDialogState extends State<_TimeDialog> {
  late final List<int> _times = [
    widget.initialMinutes % 1440,
    (widget.initialEnd ?? widget.initialMinutes + 60) % 1440,
  ];
  int _step = 0;
  bool _hour = true;
  String _buffer = '';
  String? _error;

  String _pad(int n) => n.toString().padLeft(2, '0');
  String _value(bool hour) => hour == _hour && _buffer.isNotEmpty
      ? _buffer.padRight(2, '_')
      : _pad(hour ? _times[_step] ~/ 60 : _times[_step] % 60);

  bool _complete() {
    if (_buffer.length != 1) return true;
    setState(() => _error = AppLocalizations.of(context).timeCompleteDigits);
    return false;
  }

  void _key(String key) => setState(() {
    _error = null;
    if (key == 'back') {
      if (_buffer.isEmpty) _buffer = _value(_hour);
      _buffer = _buffer.substring(0, _buffer.length - 1);
      return;
    }
    final digits = '$_buffer$key';
    final next = digits.length > 2
        ? digits.substring(digits.length - 2)
        : digits;
    if (next.length == 1) {
      _buffer = next;
      return;
    }
    final value = int.parse(next);
    if (value > (_hour ? 23 : 59)) {
      _error = AppLocalizations.of(context).timeInvalid;
      _buffer = '';
      return;
    }
    _times[_step] = _hour
        ? value * 60 + _times[_step] % 60
        : (_times[_step] ~/ 60) * 60 + value;
    _buffer = '';
    if (_hour) _hour = false;
  });

  void _selectStep(int step) {
    if (!_complete()) return;
    setState(() {
      _step = step;
      _hour = true;
      _error = null;
    });
  }

  void _confirm() {
    if (!_complete()) return;
    if (widget.range && _step == 0) {
      _selectStep(1);
      return;
    }
    if (widget.range && _times[0] == _times[1]) {
      setState(() => _error = AppLocalizations.of(context).timeEndDifferent);
      return;
    }
    Navigator.pop(context, (
      start: _times[0],
      end: widget.range ? _times[1] + (_times[1] < _times[0] ? 1440 : 0) : null,
    ));
  }

  KeyEventResult _keyboard(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final character = event.character;
    if (character != null && RegExp(r'^\d$').hasMatch(character)) {
      _key(character);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.backspace) {
      _key('back');
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final t = SelaTokens.of(context);
    final l10n = AppLocalizations.of(context);
    final reduce = MediaQuery.disableAnimationsOf(context);
    final title = widget.range
        ? (_step == 0 ? l10n.timeStart : l10n.timeEnd)
        : widget.title ?? l10n.timeSelect;
    return Dialog(
      key: const ValueKey('selaTimePicker'),
      backgroundColor: t.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(5),
        side: BorderSide(color: t.ink, width: 1.5),
      ),
      child: Focus(
        autofocus: true,
        onKeyEvent: _keyboard,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 344),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              title.toUpperCase(),
                              key: const ValueKey('timePickerTitle'),
                              style: SelaType.display(26, color: t.ink),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Transform.rotate(
                            angle: -.06,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(color: t.danger),
                                borderRadius: BorderRadius.circular(2),
                              ),
                              child: Text(
                                l10n.time24Hour,
                                style: SelaType.display(12, color: t.danger),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      if (widget.helpText != null) ...[
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            widget.helpText!,
                            style: TextStyle(color: t.inkMuted),
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],
                      if (widget.range) ...[
                        Row(
                          children: [
                            for (var i = 0; i < 2; i++)
                              Expanded(
                                child: Padding(
                                  padding: EdgeInsets.only(
                                    right: i == 0 ? 12 : 0,
                                  ),
                                  child: InkWell(
                                    key: ValueKey('timeStep-$i'),
                                    onTap: () => _selectStep(i),
                                    child: Container(
                                      padding: const EdgeInsets.fromLTRB(
                                        2,
                                        4,
                                        2,
                                        8,
                                      ),
                                      decoration: BoxDecoration(
                                        border: Border(
                                          bottom: BorderSide(
                                            color: _step == i ? t.ink : t.line,
                                            width: _step == i ? 2 : 1,
                                          ),
                                        ),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '${i + 1} · ${i == 0 ? l10n.labelStart : l10n.labelEnd}',
                                            style: SelaType.display(
                                              13,
                                              color: t.inkMuted,
                                            ),
                                          ),
                                          Text(
                                            MinutesOfDay.format(_times[i]),
                                            style: SelaType.mono(
                                              16,
                                              color: t.ink,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 18),
                      ],
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Flexible(
                            child: _digit(true, l10n.timeHour, t, reduce),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: SizedBox(
                              height: 82,
                              child: Center(
                                child: Text(
                                  ':',
                                  style: SelaType.display(
                                    38,
                                    color: t.inkMuted,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Flexible(
                            child: _digit(false, l10n.timeMinute, t, reduce),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      GridView(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              mainAxisSpacing: 7,
                              crossAxisSpacing: 7,
                              mainAxisExtent: 49,
                            ),
                        children: [
                          for (final key in [
                            '1',
                            '2',
                            '3',
                            '4',
                            '5',
                            '6',
                            '7',
                            '8',
                            '9',
                            '00',
                            '0',
                            'back',
                          ])
                            OutlinedButton(
                              key: ValueKey('timeKey-$key'),
                              onPressed: () => _key(key),
                              style: OutlinedButton.styleFrom(
                                padding: EdgeInsets.zero,
                                foregroundColor: t.ink,
                                side: BorderSide(color: t.line),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ),
                              child: key == 'back'
                                  ? Icon(
                                      Icons.backspace_outlined,
                                      semanticLabel: l10n.timeErase,
                                      size: 22,
                                    )
                                  : Text(
                                      key,
                                      style: SelaType.display(25, color: t.ink),
                                    ),
                            ),
                        ],
                      ),
                      if (_error != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Text(
                            _error!,
                            style: TextStyle(color: t.danger),
                            semanticsLabel: _error,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const DashedLine(),
              ColoredBox(
                color: t.surfaceAlt,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: TextButton(
                            key: const ValueKey('timeCancel'),
                            onPressed: () => Navigator.pop(
                              context,
                              widget.skipText != null ||
                                      (widget.range && _step == 1)
                                  ? (
                                      start: widget.range ? _times[0] : null,
                                      end: null,
                                    )
                                  : null,
                            ),
                            child: Text(
                              widget.skipText ??
                                  (widget.range && _step == 1
                                      ? l10n.timeNoEnd
                                      : l10n.actionCancel),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: FilledButton(
                          key: const ValueKey('timeConfirm'),
                          onPressed: _confirm,
                          child: Text(
                            widget.range && _step == 0
                                ? l10n.timeNextEnd
                                : l10n.timeUse,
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

  Widget _digit(bool hour, String label, SelaTokens t, bool reduce) {
    final selected = _hour == hour;
    final value = _value(hour);
    final duration = reduce ? Duration.zero : const Duration(milliseconds: 140);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween(end: selected ? -.035 : 0),
          duration: duration,
          builder: (context, angle, child) =>
              Transform.rotate(angle: angle, child: child),
          child: Semantics(
            label: '$label, $value',
            button: true,
            selected: selected,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                key: ValueKey(hour ? 'timeHour' : 'timeMinute'),
                onTap: () {
                  if (_complete()) {
                    setState(() {
                      _hour = hour;
                      _error = null;
                    });
                  }
                },
                child: AnimatedContainer(
                  duration: duration,
                  width: 102,
                  height: 82,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected ? t.ink : t.surface,
                    border: Border.all(color: selected ? t.ink : t.line),
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: AnimatedSwitcher(
                    duration: duration,
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween(
                          begin: const Offset(0, .08),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    ),
                    child: Text(
                      value,
                      key: ValueKey(value),
                      style: SelaType.display(
                        60,
                        color: selected ? t.surface : t.ink,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 9),
        Text(label.toUpperCase(), style: SelaType.mono(11, color: t.inkMuted)),
      ],
    );
  }
}
