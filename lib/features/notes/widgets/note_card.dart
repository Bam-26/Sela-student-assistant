import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/router.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/stempel.dart';
import '../../../domain/engines/note_snippet.dart';
import '../../../domain/entities/item.dart';
import '../../../domain/entities/time_types.dart';

/// One note in the Notes list (DESIGN: "Kepala berlubang", B-A): a navy
/// header with the tags (or a small NOTE stamp) and when it last changed,
/// a perforation with side notches, then the title and the first lines
/// of the note as typed (at most three, see [noteSnippet]), then "+N more".
class NoteCard extends StatelessWidget {
  const NoteCard({super.key, required this.note, required this.today});

  final Item note;
  final LocalDate today;

  @override
  Widget build(BuildContext context) {
    final t = SelaTokens.of(context);
    final l10n = AppLocalizations.of(context);
    final snippet = noteSnippet(note.body);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        key: ValueKey('note-${note.id}'),
        color: t.surface,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: t.ink),
          borderRadius: BorderRadius.circular(3),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push(AppRoutes.note(note.id)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Header(note: note, today: today),
              const _Tear(),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      note.title.isEmpty ? l10n.noteUntitled : note.title,
                      style: SelaType.display(
                        21,
                        color: t.ink,
                        weight: FontWeight.w600,
                      ),
                    ),
                    if (snippet.text.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        snippet.text,
                        key: ValueKey('noteSnippet-${note.id}'),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: t.inkMuted,
                          fontSize: 13,
                          height: 1.4,
                        ),
                      ),
                    ],
                    if (snippet.hiddenLines > 0) ...[
                      const SizedBox(height: 2),
                      Text(
                        l10n.noteMoreLines(snippet.hiddenLines),
                        key: ValueKey('noteMore-${note.id}'),
                        style: SelaType.display(
                          13,
                          color: t.inkMuted,
                          weight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.note, required this.today});

  final Item note;
  final LocalDate today;

  @override
  Widget build(BuildContext context) {
    final t = SelaTokens.of(context);
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final changed = note.updatedAt;
    final date = DateFormat.MMMd(locale).format(changed);
    // Today's notes also say when; older ones only which day.
    final when = LocalDate.fromDateTime(changed) == today
        ? '$date · ${MinutesOfDay.format(MinutesOfDay.fromDateTime(changed))}'
        : date;
    final style = SelaType.display(
      13,
      color: t.onChrome,
      weight: FontWeight.w600,
    );
    return ColoredBox(
      color: t.chrome,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 5, 12, 5),
        child: Row(
          children: [
            Expanded(
              child: note.tags.isEmpty
                  ? Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: _NoteStamp(label: l10n.typeNote),
                    )
                  : Text(
                      note.tags.map((tag) => '#$tag').join('  '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: style,
                    ),
            ),
            const SizedBox(width: SelaSpacing.sm),
            Text(when, style: style.copyWith(color: t.chromeMuted)),
          ],
        ),
      ),
    );
  }
}

/// The small outline stamp a note without tags carries in its header.
class _NoteStamp extends StatelessWidget {
  const _NoteStamp({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final t = SelaTokens.of(context);
    final reduce = MediaQuery.textScalerOf(context).scale(10) > 11.5;
    return Transform.rotate(
      angle: reduce ? 0 : -0.035,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(color: t.chromeMuted),
          borderRadius: BorderRadius.circular(2),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5),
          child: Text(
            label,
            style: SelaType.display(
              12,
              color: t.chromeMuted,
              weight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

/// Perforation under the header, with a notch bitten out of each side.
/// It overlays the join, so it adds no vertical space.
class _Tear extends StatelessWidget {
  const _Tear();

  @override
  Widget build(BuildContext context) {
    final t = SelaTokens.of(context);
    return SizedBox(
      height: 1,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          const Positioned(left: 0, right: 0, top: -0.5, child: DashedLine()),
          for (final left in [true, false])
            Positioned(
              left: left ? -7 : null,
              right: left ? null : -7,
              top: -6.5,
              child: Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: t.background,
                  shape: BoxShape.circle,
                  border: Border.all(color: t.ink),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
