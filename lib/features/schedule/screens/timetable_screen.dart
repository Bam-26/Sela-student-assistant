import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/format.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/providers.dart';
import '../../../core/router.dart';
import '../../../core/theme/course_palette.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/editor_sheet.dart';
import '../../../core/widgets/stempel.dart';
import '../../../core/widgets/today_button.dart';
import '../../../domain/engines/week_list.dart';
import '../../../domain/entities/course.dart';
import '../../../domain/entities/semester.dart';
import '../../../domain/entities/time_types.dart';
import '../../../domain/importers/timetable_import.dart';
import '../providers.dart';
import '../widgets/course_editor.dart';
import '../widgets/import_flow.dart';
import '../widgets/semester_form.dart';
import '../widgets/semester_ticket.dart';

/// More → Timetable: the active semester, the course list, XMUM import.
class TimetableScreen extends ConsumerWidget {
  const TimetableScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    final semester = ref.watch(activeSemesterProvider).value;
    final courses = ref.watch(coursesProvider).value ?? const <Course>[];
    final sessions = ref.watch(activeSessionsProvider).value ?? const [];

    return Scaffold(
      appBar: AppBar(
        leadingWidth: 52,
        titleSpacing: 0,
        title: Text(l10n.moreTimetable),
        actions: [
          IconButton(
            tooltip: l10n.importXmum,
            icon: const Icon(Icons.upload_file_outlined),
            onPressed: () => _import(context, ref, semester),
          ),
          const TodayButton(),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          SelaSpacing.lg,
          SelaSpacing.lg,
          SelaSpacing.lg,
          96,
        ),
        children: [
          _SemesterCard(
            semester: semester,
            onEdit: () => _editSemester(context, ref, semester),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.coursesTitle,
                  style: SelaType.display(17, color: t.ink),
                ),
              ),
              Text(
                l10n.timetableCourseCount(courses.length),
                style: TextStyle(fontSize: 12, color: t.inkMuted),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (courses.isEmpty)
            _EmptyTimetable(onImport: () => _import(context, ref, semester))
          else
            for (final c in courses)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Ticket(
                  fill: t.surface,
                  stubColor: t.surfaceAlt,
                  stubWidth: 38,
                  side: BorderSide(color: t.ink),
                  tearColor: t.line,
                  radius: 3,
                  stub: Icon(
                    Icons.menu_book_outlined,
                    size: 18,
                    color: CoursePalette.colorAt(c.colorIndex),
                  ),
                  bodyPadding: const EdgeInsets.fromLTRB(10, 12, 4, 12),
                  onTap: () => context.push(AppRoutes.course(c.id)),
                  body: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              c.code,
                              style: SelaType.mono(11, color: t.inkMuted),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              c.title,
                              style: SelaType.display(22, color: t.ink),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              l10n.courseSessionsCount(
                                sessions
                                    .where((s) => s.courseId == c.id)
                                    .length,
                              ),
                              style: TextStyle(fontSize: 12, color: t.inkMuted),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.chevron_right, color: t.inkMuted, size: 18),
                    ],
                  ),
                ),
              ),
          const SizedBox(height: 12),
          Material(
            color: Colors.transparent,
            shape: TicketBorder(
              outline: t.line,
              radius: 3,
              stubWidth: 0,
              notch: 0,
            ),
            child: TextButton.icon(
              key: const ValueKey('addCourse'),
              style: TextButton.styleFrom(
                minimumSize: const Size.fromHeight(46),
              ),
              onPressed: () => _addCourse(context, ref, courses.length),
              icon: const Icon(Icons.add, size: 18),
              label: Text(l10n.addCourse),
            ),
          ),
        ],
      ),
    );
  }

  Semester _newSemester(WidgetRef ref, AppLocalizations l10n) {
    final today = LocalDate.fromDateTime(ref.read(clockProvider).now());
    return Semester(
      id: ref.read(idGeneratorProvider)(),
      name: l10n.semesterDefaultName,
      week1Monday: today.mondayOfWeek,
      isActive: true,
    );
  }

  Future<void> _editSemester(
    BuildContext context,
    WidgetRef ref,
    Semester? current,
  ) async {
    final l10n = AppLocalizations.of(context);
    var draft = current ?? _newSemester(ref, l10n);
    final saved = await showEditorSheet<Semester>(
      context,
      (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 20),
          child: SemesterTicket(
            title: l10n.semesterEditTitle,
            footer: ColoredBox(
              color: SelaTokens.of(context).surfaceAlt,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(l10n.actionCancel),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton(
                        key: const ValueKey('editorSave'),
                        onPressed: () => Navigator.pop(context, draft),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(l10n.actionSave),
                            const SizedBox(width: 7),
                            const Icon(Icons.check, size: 16),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            child: SemesterForm(initial: draft, onChanged: (s) => draft = s),
          ),
        ),
      ),
    );
    if (saved == null) return;
    await ref
        .read(timetableActionsProvider)
        .saveActiveSemester(
          saved.copyWith(
            name: saved.name.isEmpty ? l10n.semesterDefaultName : saved.name,
          ),
        );
  }

  Future<void> _addCourse(BuildContext context, WidgetRef ref, int n) async {
    final course = await showEditorSheet<Course>(
      context,
      (_) => CourseEditor(
        initial: Course(
          id: ref.read(idGeneratorProvider)(),
          code: '',
          title: '',
          colorIndex: n,
        ),
      ),
    );
    if (course != null) {
      await ref.read(timetableActionsProvider).saveCourse(course);
    }
  }

  Future<void> _import(
    BuildContext context,
    WidgetRef ref,
    Semester? semester,
  ) async {
    final l10n = AppLocalizations.of(context);
    final plan = await pickAndImportXmum(
      context,
      ref,
      semester ?? _newSemester(ref, l10n),
    );
    if (plan == null || !context.mounted) return;
    final settings = await ref.read(settingsProvider.future);
    final (days, added) = studyDaysAfterImport(
      settings.studyDays,
      plan.weekdays,
    );
    if (added.isNotEmpty) {
      await ref
          .read(settingsProvider.notifier)
          .save(settings.copyWith(studyDays: days));
    }
    if (context.mounted) showImportResult(context, plan, added);
  }
}

class _SemesterCard extends StatelessWidget {
  const _SemesterCard({required this.semester, required this.onEdit});

  final Semester? semester;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    final s = semester;
    return SemesterTicket(
      title: l10n.onbSemesterTitle,
      action: s == null
          ? TextButton(
              onPressed: onEdit,
              style: TextButton.styleFrom(foregroundColor: t.onChrome),
              child: Text(l10n.semesterSetUp),
            )
          : IconButton(
              key: const ValueKey('editSemester'),
              tooltip: l10n.actionEdit,
              icon: Icon(Icons.edit_outlined, size: 18, color: t.onChrome),
              onPressed: onEdit,
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 15, 14, 12),
            child: Text(
              s?.name ?? l10n.semesterNone,
              style: SelaType.display(25, color: t.ink),
            ),
          ),
          if (s != null) ...[
            const DashedLine(),
            ColoredBox(
              color: t.surfaceAlt,
              child: IntrinsicHeight(
                child: Row(
                  children: [
                    Expanded(
                      flex: 5,
                      child: _fact(
                        context,
                        l10n.timetableWeek1Starts,
                        Fmt.date(context, s.week1Monday),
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
                      flex: 4,
                      child: _fact(
                        context,
                        l10n.timetableDuration,
                        l10n.timetableWeeks(s.weekCount),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (s.breakWeeks.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
                child: Text(
                  l10n.semesterBreaksSummary(formatWeekList(s.breakWeeks)),
                  style: TextStyle(color: t.inkMuted, fontSize: 12),
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _fact(BuildContext context, String label, String value) {
    final t = SelaTokens.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: SelaType.mono(11, color: t.inkMuted),
          ),
          const SizedBox(height: 5),
          Text(value, style: SelaType.display(20, color: t.ink)),
        ],
      ),
    );
  }
}

class _EmptyTimetable extends StatelessWidget {
  const _EmptyTimetable({required this.onImport});
  final VoidCallback onImport;
  @override
  Widget build(BuildContext context) {
    final t = SelaTokens.of(context);
    final l10n = AppLocalizations.of(context);
    return Material(
      color: t.background,
      shape: TicketBorder(outline: t.line, radius: 3, stubWidth: 0, notch: 0),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 24, 12, 18),
        child: Column(
          children: [
            Transform.rotate(
              angle: -.07,
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: t.surface,
                  border: Border.all(color: t.ink),
                  borderRadius: BorderRadius.circular(3),
                ),
                child: Icon(
                  Icons.event_available_outlined,
                  size: 25,
                  color: t.ink,
                ),
              ),
            ),
            const SizedBox(height: 15),
            Text(
              l10n.timetableFreshSemester,
              style: SelaType.display(22, color: t.ink),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.emptyTimetable,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: t.inkMuted, height: 1.5),
            ),
            const SizedBox(height: 17),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onImport,
                icon: const Icon(Icons.upload_file_outlined, size: 18),
                label: Text(l10n.importXmum, textAlign: TextAlign.center),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
