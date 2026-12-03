import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';

import '../l10n/app_localizations.dart';

/// Imported notes and rules must not trigger tracking requests or read
/// local files just by being previewed. Text formatting remains available.
class LocalMarkdown extends StatelessWidget {
  const LocalMarkdown({super.key, required this.data, this.selectable = false});
  final String data;
  final bool selectable;

  @override
  Widget build(BuildContext context) => MarkdownBody(
    data: data,
    selectable: selectable,
    imageBuilder: (_, _, alt) => Text(
      alt == null || alt.isEmpty
          ? AppLocalizations.of(context).markdownImageHidden
          : '${AppLocalizations.of(context).markdownImageHidden} · $alt',
    ),
  );
}
