import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format.dart';
import '../../../core/haptics.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/editor_sheet.dart';
import '../../../domain/entities/item.dart';
import '../../../domain/parsing/wish_link.dart';
import '../../input/widgets/chip_editors.dart';
import '../../items/providers.dart';
import '../../items/widgets/item_feedback.dart';
import '../wish_actions.dart';

const activityDurationChoices = <int?>[null, 15, 30, 60, 90, 120, 180];

/// Opens the add/edit wish sheet. [item] edits it; [prefill] presets a new
/// wish (from the input bar's preview). Returns the saved item.
Future<Item?> showWishEditor(
  BuildContext context, {
  Item? item,
  Item? prefill,
  WishKind kind = WishKind.activity,
}) => showEditorSheet<Item>(
  context,
  (_) => WishEditorSheet(item: item, prefill: prefill, kind: kind),
);

/// Thing/Activity toggle, title, then that kind's optional fields. Fields of
/// the other kind are kept, so flipping the toggle back loses nothing.
class WishEditorSheet extends ConsumerStatefulWidget {
  const WishEditorSheet({
    super.key,
    this.item,
    this.prefill,
    this.kind = WishKind.activity,
  });

  final Item? item;
  final Item? prefill;
  final WishKind kind;

  @override
  ConsumerState<WishEditorSheet> createState() => _WishEditorState();
}

class _WishEditorState extends ConsumerState<WishEditorSheet> {
  late final Item? _start = widget.item ?? widget.prefill;
  late WishKind _kind = _start?.wishKind ?? widget.kind;
  late int? _estimate = _start?.estimateMinutes;
  late final String _currency =
      _start?.priceCurrency ??
      ref.read(settingsProvider).value?.currency ??
      'MYR';
  late final _title = TextEditingController(text: _start?.title ?? '');
  late final _price = TextEditingController(
    text: _start?.priceMinor == null
        ? ''
        : amountToText(_start!.priceMinor!, _currency),
  );
  late final _link = TextEditingController(text: _start?.link ?? '');
  late final _place = TextEditingController(text: _start?.location ?? '');
  late final _note = TextEditingController(text: _start?.body ?? '');
  bool _titleMissing = false;
  bool _priceInvalid = false;
  bool _linkInvalid = false;

  @override
  void dispose() {
    _title.dispose();
    _price.dispose();
    _link.dispose();
    _place.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final title = _title.text.trim();
    final isThing = _kind == WishKind.thing;
    final priceText = _price.text.trim();
    final minor = priceText.isEmpty
        ? null
        : amountFromText(priceText, _currency);
    final linkText = _link.text.trim();
    final link = normalizeWishLink(linkText);
    final priceInvalid = isThing && priceText.isNotEmpty && minor == null;
    final linkInvalid = linkText.isNotEmpty && link == null;
    if (title.isEmpty || priceInvalid || linkInvalid) {
      setState(() {
        _titleMissing = title.isEmpty;
        _priceInvalid = priceInvalid;
        _linkInvalid = linkInvalid;
      });
      return;
    }
    final now = ref.read(clockProvider).now();
    final place = _place.text.trim();
    final base =
        _start ??
        Item(
          id: '',
          type: ItemType.someday,
          title: title,
          createdAt: now,
          updatedAt: now,
        );
    var saved = base.copyWith(
      id: widget.item?.id ?? ref.read(idGeneratorProvider)(),
      type: ItemType.someday,
      title: title,
      body: _note.text.trim(),
      link: link,
      wishKind: _kind,
      createdAt: widget.item?.createdAt ?? now,
      updatedAt: now,
    );
    saved = isThing
        ? saved.copyWith(
            priceMinor: minor,
            priceCurrency: minor == null ? null : _currency,
          )
        : saved.copyWith(
            location: place.isEmpty ? null : place,
            estimateMinutes: _estimate,
            boughtAt: null,
          );
    final navigator = Navigator.of(context);
    await ref.read(itemActionsProvider).save(saved);
    Haptics.success();
    if (navigator.mounted) navigator.pop(saved);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isThing = _kind == WishKind.thing;
    final openable = normalizeWishLink(_link.text.trim());
    return EditorSheet(
      title: widget.item == null ? l10n.wishNewTitle : l10n.wishEditTitle,
      onSave: _save,
      leadingAction: widget.item == null
          ? null
          : DeleteStampButton(
              onPressed: () async {
                final navigator = Navigator.of(context);
                final deleted = await deleteItemWithUndo(
                  context,
                  ref,
                  widget.item!,
                );
                if (deleted && navigator.mounted) navigator.pop();
              },
            ),
      children: [
        SegmentedButton<WishKind>(
          key: const ValueKey('wishKind'),
          showSelectedIcon: false,
          expandedInsets: EdgeInsets.zero,
          style: const ButtonStyle(tapTargetSize: MaterialTapTargetSize.padded),
          segments: [
            ButtonSegment(
              value: WishKind.thing,
              icon: const Icon(Icons.shopping_bag_outlined),
              label: Text(
                l10n.wishKindThing,
                key: const ValueKey('wishKind-thing'),
              ),
            ),
            ButtonSegment(
              value: WishKind.activity,
              icon: const Icon(Icons.explore_outlined),
              label: Text(
                l10n.wishKindActivity,
                key: const ValueKey('wishKind-activity'),
              ),
            ),
          ],
          selected: {_kind},
          onSelectionChanged: (s) => setState(() => _kind = s.first),
        ),
        const SizedBox(height: SelaSpacing.lg),
        TextField(
          key: const ValueKey('wishTitle'),
          controller: _title,
          autofocus: widget.item == null && _title.text.isEmpty,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: l10n.labelTitle,
            errorText: _titleMissing ? l10n.errorRequired : null,
          ),
        ),
        const SizedBox(height: SelaSpacing.md),
        if (isThing) ...[
          TextField(
            key: const ValueKey('wishPrice'),
            controller: _price,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
            ],
            decoration: InputDecoration(
              labelText: l10n.wishPrice,
              prefixText: '$_currency ',
              errorText: _priceInvalid ? l10n.wishPriceInvalid : null,
              errorMaxLines: 2,
            ),
          ),
          const SizedBox(height: SelaSpacing.md),
        ] else ...[
          TextField(
            key: const ValueKey('wishPlace'),
            controller: _place,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(labelText: l10n.wishPlace),
          ),
          const SizedBox(height: SelaSpacing.md),
          Text(
            l10n.wishDuration,
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: SelaSpacing.sm),
          Wrap(
            spacing: SelaSpacing.sm,
            runSpacing: SelaSpacing.sm,
            children: [
              for (final m in activityDurationChoices)
                ChoiceChip(
                  key: ValueKey('estimate-$m'),
                  label: Text(
                    m == null ? l10n.estimateNone : Fmt.duration(l10n, m),
                  ),
                  materialTapTargetSize: MaterialTapTargetSize.padded,
                  selected: _estimate == m,
                  onSelected: (_) => setState(() => _estimate = m),
                ),
            ],
          ),
          const SizedBox(height: SelaSpacing.md),
        ],
        TextField(
          key: const ValueKey('wishLink'),
          controller: _link,
          keyboardType: TextInputType.url,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: l10n.wishLink,
            errorText: _linkInvalid ? l10n.wishLinkInvalid : null,
            suffixIcon: openable == null
                ? null
                : IconButton(
                    key: const ValueKey('wishLinkOpen'),
                    tooltip: l10n.wishLinkOpen,
                    onPressed: () => openWishLink(context, openable),
                    icon: const Icon(Icons.open_in_new),
                  ),
          ),
        ),
        const SizedBox(height: SelaSpacing.md),
        TextField(
          key: const ValueKey('wishNote'),
          controller: _note,
          minLines: 1,
          maxLines: 4,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(labelText: l10n.wishNote),
        ),
      ],
    );
  }
}
