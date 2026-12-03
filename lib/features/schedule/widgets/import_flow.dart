import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/providers.dart';
import '../../../core/theme/course_palette.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/sela_snack_bar.dart';
import '../../../domain/entities/semester.dart';
import '../../../domain/importers/timetable_import.dart';
import '../../../domain/importers/xmum_timetable_parser.dart';
import '../providers.dart';

/// Pick an XMUM timetable file → parse → preview → (on confirm) save into
/// [semester] (activated in the same transaction). Returns the saved plan,
/// or null when cancelled or nothing usable was found (the user is told).
Future<TimetableImportPlan?> pickAndImportXmum(
  BuildContext context,
  WidgetRef ref,
  Semester semester,
) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  String? html;
  try {
    html = await ref.read(timetableFilePickerProvider).pickHtml();
  } catch (_) {
    messenger.showSnackBar(selaSnackBar(content: Text(l10n.importFailed)));
    return null;
  }
  if (html == null) return null;
  final result = XmumTimetableParser(defaultWeekCount: semester.weekCount)
      .parse(html);
  if (result.sessions.isEmpty) {
    messenger.showSnackBar(selaSnackBar(content: Text(l10n.importNoClasses)));
    return null;
  }
  if (!context.mounted) return null;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => _PreviewDialog(result: result),
  );
  if (confirmed != true) return null;
  try {
    return await ref
        .read(timetableActionsProvider)
        .importXmum(result, semester);
  } on Object {
    if (context.mounted) {
      messenger.showSnackBar(
        selaSnackBar(content: Text(l10n.importSaveFailed)),
      );
    }
    return null;
  }
}

/// Tells the user what an import did: "N classes imported ✓" and, when
/// study days were added, "Saturday classes found — added Saturday …".
void showImportResult(
  BuildContext context,
  TimetableImportPlan plan,
  List<int> addedDays,
) {
  final l10n = AppLocalizations.of(context);
  final text = addedDays.isEmpty
      ? l10n.importDone(plan.sessions.length)
      : l10n.importAddedDays(Fmt.weekdayList(context, addedDays));
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(selaSnackBar(content: Text(text)));
}

class _PreviewDialog extends StatelessWidget {
  const _PreviewDialog({required this.result});

  final XmumParseResult result;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.importPreviewTitle(result.sessions.length)),
      content: SizedBox(
        width: double.maxFinite,
        child: ImportPreviewList(result: result),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(l10n.importConfirm),
        ),
      ],
    );
  }
}

/// Parsed classes: course, day, time, venue, weeks (+ a warnings note).
class ImportPreviewList extends StatelessWidget {
  const ImportPreviewList({super.key, required this.result});

  final XmumParseResult result;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    final codes = result.courseCodes;
    return ListView(
      shrinkWrap: true,
      children: [
        if (result.warnings.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: SelaSpacing.sm),
            child: Text(
              l10n.importWarnings(result.warnings.length),
              style: TextStyle(color: t.warning),
            ),
          ),
        for (final s in result.sessions)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: CoursePalette.colorAt(codes.indexOf(s.code)),
                borderRadius: BorderRadius.circular(SelaRadii.pill),
              ),
            ),
            minLeadingWidth: 12,
            title: Text('${s.code} · ${s.title}'),
            subtitle: Text(
              '${Fmt.weekday(context, s.weekday)} '
              '${Fmt.timeRange(s.startMinutes, s.endMinutes)} · '
              '${s.venue ?? l10n.venueTbc} · '
              '${l10n.weekRange(s.weekStart, s.weekEnd)}',
            ),
          ),
      ],
    );
  }
}
