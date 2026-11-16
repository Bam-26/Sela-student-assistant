import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/course_palette.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/editor_sheet.dart';
import '../../../domain/entities/course.dart';

/// Edits a course's code, title, lecturer, color and elective flag.
/// Pops with the edited [Course].
class CourseEditor extends StatefulWidget {
  const CourseEditor({super.key, required this.initial});

  final Course initial;

  @override
  State<CourseEditor> createState() => _CourseEditorState();
}

class _CourseEditorState extends State<CourseEditor> {
  late final _code = TextEditingController(text: widget.initial.code);
  late final _title = TextEditingController(text: widget.initial.title);
  late final _lecturer = TextEditingController(
    text: widget.initial.lecturer ?? '',
  );
  late int _color = widget.initial.colorIndex % CoursePalette.colors.length;
  late bool _elective = widget.initial.isElective;

  @override
  void dispose() {
    _code.dispose();
    _title.dispose();
    _lecturer.dispose();
    super.dispose();
  }

  bool get _valid => _code.text.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    return EditorSheet(
      title: l10n.courseEditTitle,
      onSave: _valid
          ? () {
              final lecturer = _lecturer.text.trim();
              final code = _code.text.trim().toUpperCase();
              final title = _title.text.trim();
              Navigator.pop(
                context,
                widget.initial.copyWith(
                  code: code,
                  title: title.isEmpty ? code : title,
                  lecturer: lecturer.isEmpty ? null : lecturer,
                  colorIndex: _color,
                  isElective: _elective,
                ),
              );
            }
          : null,
      children: [
        TextField(
          key: const ValueKey('courseCode'),
          controller: _code,
          textCapitalization: TextCapitalization.characters,
          decoration: InputDecoration(
            labelText: l10n.courseCode,
            errorText: _valid ? null : l10n.errorRequired,
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: SelaSpacing.md),
        TextField(
          key: const ValueKey('courseTitle'),
          controller: _title,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(labelText: l10n.courseTitle),
        ),
        const SizedBox(height: SelaSpacing.md),
        TextField(
          controller: _lecturer,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(labelText: l10n.courseLecturer),
        ),
        const SizedBox(height: SelaSpacing.lg),
        Text(l10n.courseColor, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: SelaSpacing.sm),
        Wrap(
          spacing: SelaSpacing.sm,
          runSpacing: SelaSpacing.sm,
          children: [
            for (var i = 0; i < CoursePalette.colors.length; i++)
              Semantics(
                button: true,
                selected: i == _color,
                label: CoursePalette.names[i],
                child: InkWell(
                  borderRadius: BorderRadius.circular(SelaRadii.block),
                  onTap: () => setState(() => _color = i),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: CoursePalette.colors[i],
                      borderRadius: BorderRadius.circular(SelaRadii.block),
                      border: Border.all(
                        color: i == _color ? t.ink : Colors.transparent,
                        width: 3,
                      ),
                    ),
                    child: i == _color
                        ? Icon(
                            Icons.check,
                            color: CoursePalette.onColor(
                              CoursePalette.colors[i],
                            ),
                          )
                        : null,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: SelaSpacing.sm),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.courseElective),
          value: _elective,
          onChanged: (v) => setState(() => _elective = v),
        ),
      ],
    );
  }
}
