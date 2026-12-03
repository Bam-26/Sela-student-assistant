import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/course_palette.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/stempel.dart';
import '../../../domain/entities/course.dart';

/// The course picker, a twin of the type sheet: a navy header, then one
/// small ticket per course (a course-colour dot and the code on the stub,
/// the full name in the body). The current course has a navy stub and a
/// bold name; no stamp. "No course" is a dashed, unprinted ticket.
/// Returns the course id, `''` for "no course", null when dismissed.
Future<String?> showCoursePickerSheet(
  BuildContext context,
  List<Course> courses,
  String? currentId,
) {
  final t = SelaTokens.of(context);
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: t.surface,
    clipBehavior: Clip.antiAlias,
    builder: (_) => CoursePickerSheet(courses: courses, currentId: currentId),
  );
}

class CoursePickerSheet extends StatelessWidget {
  const CoursePickerSheet({
    super.key,
    required this.courses,
    required this.currentId,
  });

  final List<Course> courses;
  final String? currentId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ColoredBox(
            color: t.chrome,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                SelaSpacing.lg,
                SelaSpacing.lg,
                SelaSpacing.lg,
                SelaSpacing.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      l10n.chipPickCourse,
                      style: SelaType.display(22, color: t.onChrome),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.coursePickerHint,
                    style: TextStyle(
                      fontSize: 13,
                      color: t.onChrome.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.all(SelaSpacing.md),
              children: [
                for (final c in courses) ...[
                  _CourseTicket(course: c, picked: c.id == currentId),
                  const SizedBox(height: SelaSpacing.sm),
                ],
                _NoCourse(label: l10n.chipNoCourse),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CourseTicket extends StatelessWidget {
  const _CourseTicket({required this.course, required this.picked});

  final Course course;
  final bool picked;

  @override
  Widget build(BuildContext context) {
    final t = SelaTokens.of(context);
    final ink = picked ? t.onChrome : t.ink;
    return Semantics(
      selected: picked,
      button: true,
      child: Ticket(
        key: ValueKey('pickCourse-${course.id}'),
        fill: t.surface,
        stubColor: picked ? t.chrome : t.surfaceAlt,
        stubWidth: 72,
        minHeight: 52,
        radius: SelaRadii.block,
        tearColor: t.line,
        side: BorderSide(color: t.ink, width: 1.5),
        onTap: () => Navigator.pop(context, course.id),
        stub: Padding(
          padding: const EdgeInsets.symmetric(horizontal: SelaSpacing.xs),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  color: CoursePalette.colorAt(course.colorIndex),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(height: 3),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  course.code,
                  maxLines: 1,
                  style: SelaType.display(14, color: ink),
                ),
              ),
            ],
          ),
        ),
        body: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            course.title,
            style: TextStyle(
              fontSize: 15,
              height: 1.25,
              color: t.ink,
              fontWeight: picked ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

/// "No course": a dashed, unprinted ticket.
class _NoCourse extends StatelessWidget {
  const _NoCourse({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final t = SelaTokens.of(context);
    // No stub: the notch sits on the corner, so the outline is a plain box.
    final border = TicketBorder(
      stubWidth: SelaRadii.block,
      radius: SelaRadii.block,
      notch: 0,
      outline: t.line,
    );
    return Material(
      color: Colors.transparent,
      shape: border,
      child: InkWell(
        key: const ValueKey('pickCourse-none'),
        customBorder: border,
        onTap: () => Navigator.pop(context, ''),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: SelaSpacing.md),
            child: Row(
              children: [
                Icon(Icons.block, size: 18, color: t.inkMuted),
                const SizedBox(width: SelaSpacing.sm),
                Text(label, style: TextStyle(fontSize: 15, color: t.inkMuted)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
