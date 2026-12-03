import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// Stempel's one-row switch: an ink-outlined strip of options, the chosen
/// one printed navy. Used by Money (Week | Month) and Tasks (filters).
///
/// With [expand] every option gets an equal share of the row and a long
/// label wraps inside its own box, so the row never breaks into two.
class SegmentSwitch<T> extends StatelessWidget {
  const SegmentSwitch({
    super.key,
    required this.values,
    required this.value,
    required this.label,
    required this.keyOf,
    required this.onChanged,
    this.expand = false,
  });

  final List<T> values;
  final T value;
  final String Function(T) label;

  /// Each option's key, e.g. `moneySwitch-week`.
  final String Function(T) keyOf;
  final ValueChanged<T> onChanged;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final t = SelaTokens.of(context);
    final children = <Widget>[
      for (final (i, v) in values.indexed) ...[
        if (i > 0) SizedBox(width: 1, child: ColoredBox(color: t.line)),
        if (expand)
          Expanded(child: _option(v))
        else
          _option(v),
      ],
    ];
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: t.ink, width: 1.5),
        borderRadius: BorderRadius.circular(SelaRadii.block),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(SelaRadii.block - 1.5),
        child: IntrinsicHeight(
          child: Row(
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ),
    );
  }

  Widget _option(T v) => SegmentButton(
    key: ValueKey(keyOf(v)),
    label: label(v),
    selected: v == value,
    compact: expand,
    onTap: () {
      if (v != value) onChanged(v);
    },
  );
}

/// One option of a [SegmentSwitch]. Public so tests can read [selected].
class SegmentButton extends StatelessWidget {
  const SegmentButton({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.compact = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  /// Smaller type and padding, for rows of many equal options.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final t = SelaTokens.of(context);
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? t.chrome : t.surface,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: compact ? 44 : 40,
              minWidth: compact ? 0 : 64,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 2 : SelaSpacing.md,
                vertical: SelaSpacing.xs,
              ),
              child: Center(
                widthFactor: compact ? null : 1,
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: SelaType.display(
                    compact ? 13 : 15,
                    color: selected ? t.onChrome : t.ink,
                    tracking: compact ? 0.4 : 0.8,
                    height: 1.05,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
