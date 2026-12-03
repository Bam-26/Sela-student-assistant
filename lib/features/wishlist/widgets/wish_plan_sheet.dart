import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/editor_sheet.dart';
import '../../../core/widgets/pickers.dart';
import '../../../core/widgets/sela_date_picker.dart';
import '../../../core/widgets/stempel.dart';
import '../../../domain/entities/time_types.dart';

typedef WishPlan = ({LocalDate date, int? start});

Future<WishPlan?> showWishPlanSheet(
  BuildContext context, {
  required String title,
  required DateTime now,
}) => showEditorSheet<WishPlan>(
  context,
  (_) => _WishPlanSheet(title: title, now: now),
);

class _WishPlanSheet extends StatefulWidget {
  const _WishPlanSheet({required this.title, required this.now});

  final String title;
  final DateTime now;

  @override
  State<_WishPlanSheet> createState() => _WishPlanSheetState();
}

class _WishPlanSheetState extends State<_WishPlanSheet> {
  late final _today = LocalDate.fromDateTime(widget.now);
  late LocalDate _date = _today.addDays(1);
  int? _start;

  Future<void> _pickDate(AppLocalizations l10n) async {
    final picked = await showSelaDatePicker(
      context: context,
      helpText: l10n.somedayPromoteHelp,
      initialDate: _date.toDateTime(),
      firstDate: _today.toDateTime(),
      lastDate: _today.addDays(365 * 2).toDateTime(),
    );
    if (picked != null && mounted) {
      setState(() => _date = LocalDate.fromDateTime(picked));
    }
  }

  Future<void> _pickTime(AppLocalizations l10n) async {
    final picked = await askTimeOrSkip(
      context,
      _start ?? ((widget.now.hour + 1) * 60).clamp(0, 1380),
      helpText: l10n.wishPlanTimeHelp,
      skipText: l10n.wishNoTime,
    );
    if (picked != null && mounted) setState(() => _start = picked.minutes);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    final date = DateFormat(
      'EEE, d MMM',
      Localizations.localeOf(context).toLanguageTag(),
    ).format(_date.toDateTime());
    final time = _start;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(3),
    );

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 384),
            child: Material(
              key: const ValueKey('wishPlanSheet'),
              color: t.surface,
              shape: shape.copyWith(side: BorderSide(color: t.line)),
              clipBehavior: Clip.antiAlias,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ColoredBox(
                    color: t.chrome,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 15),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.wishPlanTitle,
                            style: SelaType.display(
                              28,
                              color: t.onChrome,
                              weight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.title,
                            style: TextStyle(color: t.onChrome, fontSize: 16),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: _PlanField(
                              key: const ValueKey('wishPlanDate'),
                              label: l10n.labelDate,
                              value: date,
                              icon: Icons.calendar_today_outlined,
                              onTap: () => _pickDate(l10n),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _PlanField(
                              key: const ValueKey('wishPlanTime'),
                              label: l10n.previewFieldTime,
                              optional: l10n.wishPlanOptional,
                              value: time == null
                                  ? l10n.wishNoTime
                                  : MinutesOfDay.format(time),
                              icon: Icons.schedule,
                              onTap: () => _pickTime(l10n),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const DashedLine(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            key: const ValueKey('wishPlanCancel'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: t.ink,
                              side: BorderSide(color: t.line),
                              shape: shape,
                              minimumSize: const Size(0, 44),
                              padding: const EdgeInsets.all(8),
                            ),
                            onPressed: () => Navigator.pop(context),
                            child: Text(
                              l10n.actionCancel,
                              style: SelaType.display(16, color: t.ink),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: FilledButton.icon(
                            key: const ValueKey('wishPlanSave'),
                            style: FilledButton.styleFrom(
                              backgroundColor: t.brand,
                              foregroundColor: t.onBrand,
                              shape: shape,
                              minimumSize: const Size(0, 44),
                              padding: const EdgeInsets.all(8),
                            ),
                            onPressed: () => Navigator.pop(context, (
                              date: _date,
                              start: _start,
                            )),
                            iconAlignment: IconAlignment.end,
                            icon: const Icon(Icons.check, size: 16),
                            label: Text(
                              l10n.wishPlanSave,
                              style: SelaType.display(16, color: t.onBrand),
                              textAlign: TextAlign.center,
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
        ),
      ),
    );
  }
}

class _PlanField extends StatelessWidget {
  const _PlanField({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
    this.optional,
  });

  final String label, value;
  final String? optional;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = SelaTokens.of(context);
    return Semantics(
      button: true,
      label: [label, ?optional, value].join(', '),
      onTap: onTap,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text.rich(
            TextSpan(
              text: label,
              style: SelaType.display(16, color: t.ink),
              children: [
                if (optional case final text?)
                  TextSpan(
                    text: ' · $text',
                    style: TextStyle(
                      fontFamily: 'Barlow',
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: t.inkMuted,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: Material(
              color: t.surfaceAlt,
              shape: RoundedRectangleBorder(
                side: BorderSide(color: t.line),
                borderRadius: BorderRadius.circular(3),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onTap,
                child: Container(
                  constraints: const BoxConstraints(minHeight: 44),
                  padding: const EdgeInsets.all(8),
                  child: Row(
                    children: [
                      Icon(icon, size: 16, color: t.ink),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          value,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: t.ink,
                          ),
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
    );
  }
}
