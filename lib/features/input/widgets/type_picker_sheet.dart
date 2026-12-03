import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/stempel.dart';
import '../../../domain/parsing/parse_result.dart';
import 'chip_editors.dart';

/// The "What I understood" type picker as a Stempel sheet: a navy header,
/// then one small ticket per type with its icon on the stub. The current
/// type has a navy stub and a PICKED stamp. Returns the picked type
/// (null = dismissed). Keys stay `pick-<type>`.
Future<ParseType?> pickParseType(BuildContext context, ParseType current) {
  final t = SelaTokens.of(context);
  return showModalBottomSheet<ParseType>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: t.surface,
    clipBehavior: Clip.antiAlias,
    builder: (_) => TypePickerSheet(current: current),
  );
}

class TypePickerSheet extends StatelessWidget {
  const TypePickerSheet({super.key, required this.current});

  final ParseType current;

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
                      l10n.labelType,
                      style: SelaType.display(22, color: t.onChrome),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.typePickerHint,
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
                for (final type in ParseType.values) ...[
                  _TypeTicket(type: type, picked: type == current),
                  const SizedBox(height: SelaSpacing.sm),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TypeTicket extends StatelessWidget {
  const _TypeTicket({required this.type, required this.picked});

  final ParseType type;
  final bool picked;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    return Semantics(
      selected: picked,
      button: true,
      child: Ticket(
        key: ValueKey('pick-${type.name}'),
        fill: t.surface,
        stubColor: picked ? t.chrome : t.surfaceAlt,
        stubWidth: 52,
        minHeight: 52,
        radius: SelaRadii.block,
        tearColor: t.line,
        side: BorderSide(color: t.ink, width: 1.5),
        onTap: () => Navigator.pop(context, type),
        stub: Icon(
          parseTypeIcon(type),
          size: 22,
          color: picked ? t.onChrome : t.ink,
        ),
        body: Row(
          children: [
            Expanded(
              child: Text(
                parseTypeLabel(l10n, type),
                style: TextStyle(
                  fontSize: 15,
                  color: t.ink,
                  fontWeight: picked ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
            if (picked) StampLabel(label: l10n.chipPicked),
          ],
        ),
      ),
    );
  }
}
