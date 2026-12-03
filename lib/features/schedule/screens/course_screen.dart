import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/providers.dart';
import '../../../core/theme/course_palette.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/editor_sheet.dart';
import '../../../core/widgets/sela_snack_bar.dart';
import '../../../domain/engines/occurrence_changes.dart';
import '../../../domain/entities/class_exception.dart';
import '../../../domain/entities/class_session.dart';
import '../../../domain/entities/course.dart';
import '../../../domain/entities/semester.dart';
import '../../../domain/entities/time_types.dart';
import '../providers.dart';
import '../widgets/class_slot_editor.dart';
import '../widgets/course_editor.dart';
import '../widgets/session_editor.dart';

/// One course: its weekly classes (add/edit/delete), one-off changes, and
/// "Add replacement class".
class CourseScreen extends ConsumerWidget {
  const CourseScreen({super.key, required this.courseId});

  final String courseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    final courses = ref.watch(coursesProvider);
    final course = courses.value?.where((c) => c.id == courseId).firstOrNull;
    if (course == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: courses.isLoading
              ? const CircularProgressIndicator()
              : Text(l10n.courseNotFound),
        ),
      );
    }
    final semester = ref.watch(activeSemesterProvider).value;
    final sessions = (ref.watch(activeSessionsProvider).value ?? const [])
        .where((s) => s.courseId == courseId)
        .toList();
    final exceptions = (ref.watch(exceptionsProvider).value ?? const [])
        .where((e) => e.courseId == courseId)
        .toList();
    final actions = ref.read(timetableActionsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(course.code),
        actions: [
          IconButton(
            tooltip: l10n.actionEdit,
            icon: const Icon(Icons.edit_outlined),
            onPressed: () async {
              final edited = await showEditorSheet<Course>(
                context,
                (_) => CourseEditor(initial: course),
              );
              if (edited != null) await actions.saveCourse(edited);
            },
          ),
          IconButton(
            tooltip: l10n.actionDelete,
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _deleteCourse(context, ref, course),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(SelaSpacing.lg),
        children: [
          Row(
            children: [
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: CoursePalette.colorAt(course.colorIndex),
                  borderRadius: BorderRadius.circular(SelaRadii.pill),
                ),
              ),
              const SizedBox(width: SelaSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      course.title,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    if (course.lecturer != null)
                      Text(
                        course.lecturer!,
                        style: TextStyle(color: t.inkMuted),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: SelaSpacing.xl),
          Text(
            l10n.sessionsTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: SelaSpacing.sm),
          if (sessions.isNotEmpty)
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (final s in sessions)
                    ListTile(
                      title: Text(
                        '${Fmt.weekday(context, s.weekday, short: false)} '
                        '${Fmt.timeRange(s.startMinutes, s.endMinutes)}',
                      ),
                      subtitle: Text(
                        '${s.venue ?? l10n.venueTbc} · '
                        '${l10n.weekRange(s.weekStart, s.weekEnd)}',
                      ),
                      onTap: () => _editSession(context, ref, s, semester!),
                      trailing: IconButton(
                        tooltip: l10n.actionDelete,
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => actions.deleteSession(s.id),
                      ),
                    ),
                ],
              ),
            ),
          const SizedBox(height: SelaSpacing.sm),
          Wrap(
            spacing: SelaSpacing.sm,
            runSpacing: SelaSpacing.sm,
            children: [
              OutlinedButton.icon(
                key: const ValueKey('addSession'),
                onPressed: () => _addSession(context, ref, course, semester),
                icon: const Icon(Icons.add),
                label: Text(l10n.addSession),
              ),
              FilledButton.tonalIcon(
                key: const ValueKey('addReplacement'),
                onPressed: () => _addReplacement(context, ref, course),
                icon: const Icon(Icons.event_repeat_outlined),
                label: Text(l10n.addReplacement),
              ),
            ],
          ),
          if (exceptions.isNotEmpty) ...[
            const SizedBox(height: SelaSpacing.xl),
            Text(
              l10n.changesTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: SelaSpacing.sm),
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (final e in exceptions)
                    ListTile(
                      title: Text(_describe(context, e)),
                      subtitle: e.note == null ? null : Text(e.note!),
                      trailing: IconButton(
                        tooltip: l10n.occUndo,
                        icon: const Icon(Icons.undo),
                        onPressed: () => actions.deleteException(e.id),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  static String _describe(BuildContext context, ClassException e) {
    final l10n = AppLocalizations.of(context);
    final date = Fmt.date(context, e.date);
    final time = e.newStartMinutes != null && e.newEndMinutes != null
        ? Fmt.timeRange(e.newStartMinutes!, e.newEndMinutes!)
        : '';
    return switch (e.kind) {
      ClassExceptionKind.cancelled => l10n.exceptionCancelled(date),
      ClassExceptionKind.rescheduled => l10n.exceptionMoved(
        date,
        Fmt.date(context, e.newDate ?? e.date),
        time,
      ),
      ClassExceptionKind.venueChanged => l10n.exceptionRoom(
        date,
        e.newVenue ?? l10n.venueTbc,
      ),
      ClassExceptionKind.extra => l10n.exceptionExtra(date, time),
    };
  }

  Future<void> _deleteCourse(
    BuildContext context,
    WidgetRef ref,
    Course course,
  ) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(l10n.courseDeleteConfirm(course.code)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.actionDelete),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(timetableActionsProvider).deleteCourse(course.id);
    if (context.mounted) Navigator.of(context).pop();
  }

  Future<void> _editSession(
    BuildContext context,
    WidgetRef ref,
    ClassSession session,
    Semester semester,
  ) async {
    final edited = await showEditorSheet<ClassSession>(
      context,
      (_) => SessionEditor(initial: session, weekCount: semester.weekCount),
    );
    if (edited != null) {
      await ref.read(timetableActionsProvider).saveSession(edited);
    }
  }

  Future<void> _addSession(
    BuildContext context,
    WidgetRef ref,
    Course course,
    Semester? semester,
  ) async {
    if (semester == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        selaSnackBar(
          content: Text(AppLocalizations.of(context).needSemesterFirst),
        ),
      );
      return;
    }
    final session = ClassSession(
      id: ref.read(idGeneratorProvider)(),
      courseId: course.id,
      semesterId: semester.id,
      weekday: DateTime.monday,
      startMinutes: 8 * 60,
      endMinutes: 10 * 60,
      weekEnd: semester.weekCount,
    );
    await _editSession(context, ref, session, semester);
  }

  Future<void> _addReplacement(
    BuildContext context,
    WidgetRef ref,
    Course course,
  ) async {
    final l10n = AppLocalizations.of(context);
    final today = LocalDate.fromDateTime(ref.read(clockProvider).now());
    final slot = await showEditorSheet<ClassSlot>(
      context,
      (_) => ClassSlotEditor(
        title: l10n.replacementTitle,
        date: today,
        startMinutes: 8 * 60,
        endMinutes: 10 * 60,
        withNote: true,
      ),
    );
    if (slot == null) return;
    await ref
        .read(timetableActionsProvider)
        .saveException(
          replacementClass(
            course,
            ref.read(idGeneratorProvider)(),
            date: slot.date,
            startMinutes: slot.startMinutes,
            endMinutes: slot.endMinutes,
            venue: slot.venue,
            note: slot.note,
          ),
        );
  }
}
