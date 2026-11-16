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
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/stempel.dart';
import '../../../domain/engines/week_list.dart';
import '../../../domain/entities/course.dart';
import '../../../domain/entities/semester.dart';
import '../../../domain/entities/time_types.dart';
import '../../../domain/importers/timetable_import.dart';
import '../providers.dart';
import '../widgets/course_editor.dart';
import '../widgets/import_flow.dart';
import '../widgets/semester_form.dart';

/// More → Timetable: the active semester, the course list, XMUM import.
class TimetableScreen extends ConsumerWidget {
  const TimetableScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final semester = ref.watch(activeSemesterProvider).value;
    final courses = ref.watch(coursesProvider).value ?? const <Course>[];
    final sessions = ref.watch(activeSessionsProvider).value ?? const [];

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.moreTimetable),
        actions: [
          IconButton(
            tooltip: l10n.importXmum,
            icon: const Icon(Icons.upload_file_outlined),
            onPressed: () => _import(context, ref, semester),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addCourse(context, ref, courses.length),
        icon: const Icon(Icons.add),
        label: Text(l10n.addCourse),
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
          const SizedBox(height: SelaSpacing.xl),
          if (courses.isEmpty)
            EmptyState(
              message: l10n.emptyTimetable,
              action: FilledButton.tonalIcon(
                onPressed: () => _import(context, ref, semester),
                icon: const Icon(Icons.upload_file_outlined),
                label: Text(l10n.importXmum),
              ),
            )
          else ...[
            Text(
              l10n.coursesTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: SelaSpacing.sm),
            for (final c in courses)
              Padding(
                padding: const EdgeInsets.only(bottom: SelaSpacing.sm),
                child: Ticket(
                  fill: SelaTokens.of(context).surface,
                  stubColor: CoursePalette.colorAt(c.colorIndex),
                  stubWidth: 20,
                  stub: const SizedBox.shrink(),
                  onTap: () => context.push(AppRoutes.course(c.id)),
                  body: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${c.code} · ${c.title}',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            Text(
                              l10n.courseSessionsCount(
                                sessions
                                    .where((s) => s.courseId == c.id)
                                    .length,
                              ),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.chevron_right,
                        color: SelaTokens.of(context).inkMuted,
                      ),
                    ],
                  ),
                ),
              ),
          ],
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
      (context) => StatefulBuilder(
        builder: (context, _) => EditorSheet(
          title: l10n.semesterEditTitle,
          onSave: () => Navigator.pop(context, draft),
          children: [SemesterForm(initial: draft, onChanged: (s) => draft = s)],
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
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(SelaSpacing.lg),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s?.name ?? l10n.semesterNone,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  if (s != null) ...[
                    const SizedBox(height: SelaSpacing.xs),
                    Text(
                      l10n.semesterSummary(
                        Fmt.date(context, s.week1Monday),
                        s.weekCount,
                      ),
                      style: TextStyle(color: t.inkMuted),
                    ),
                    if (s.breakWeeks.isNotEmpty)
                      Text(
                        l10n.semesterBreaksSummary(
                          formatWeekList(s.breakWeeks),
                        ),
                        style: TextStyle(color: t.inkMuted),
                      ),
                  ],
                ],
              ),
            ),
            s == null
                ? FilledButton.tonal(
                    onPressed: onEdit,
                    child: Text(l10n.semesterSetUp),
                  )
                : IconButton(
                    key: const ValueKey('editSemester'),
                    tooltip: l10n.actionEdit,
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: onEdit,
                  ),
          ],
        ),
      ),
    );
  }
}
