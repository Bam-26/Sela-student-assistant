import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/clock.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/today_button.dart';
import '../../../domain/engines/rule_extractor.dart';
import '../../../domain/entities/rules_doc.dart';
import '../../../domain/repositories/rules_repository.dart';
import '../widgets/rule_lines_preview.dart';

/// More → My Rules (SPEC F8): a markdown note with a preview that shows,
/// under each line, what Sela understood. Prefilled with the SPEC examples
/// (and saved) on first open; edits save automatically.
class RulesScreen extends ConsumerStatefulWidget {
  const RulesScreen({super.key});

  static const saveDelay = Duration(milliseconds: 500);

  @override
  ConsumerState<RulesScreen> createState() => _RulesScreenState();
}

class _RulesScreenState extends ConsumerState<RulesScreen> {
  final _controller = TextEditingController();
  late final RulesRepository _repo;
  late final Clock _clock;
  Timer? _saveTimer;
  bool _loading = true;
  bool _preview = true;
  bool _dirty = false;

  @override
  void initState() {
    super.initState();
    _repo = ref.read(rulesRepositoryProvider);
    _clock = ref.read(clockProvider);
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final prefill = AppLocalizations.of(context).rulesPrefill;
    final doc = await _repo.load();
    if (!mounted) return;
    if (doc == null) await _save(prefill);
    if (!mounted) return;
    setState(() {
      _controller.text = doc?.markdown ?? prefill;
      _loading = false;
    });
  }

  Future<void> _save(String markdown) =>
      _repo.save(RulesDoc(markdown: markdown, updatedAt: _clock.now()));

  void _onChanged(String _) {
    _dirty = true;
    _saveTimer?.cancel();
    _saveTimer = Timer(RulesScreen.saveDelay, _flush);
    setState(() {});
  }

  void _flush() {
    _saveTimer?.cancel();
    if (!_dirty) return;
    _dirty = false;
    unawaited(_save(_controller.text));
  }

  @override
  void dispose() {
    _flush();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    final text = Theme.of(context).textTheme;
    final rules = extractRules(_controller.text);
    final understood = rules.lines.where((l) => l.understood).length;
    return Scaffold(
      appBar: AppBar(
        leadingWidth: 52,
        titleSpacing: 0,
        title: Text(l10n.moreRules),
        actions: [
          IconButton(
            key: const ValueKey('rulesToggle'),
            tooltip: _preview ? l10n.rulesEdit : l10n.rulesPreview,
            icon: Icon(
              _preview ? Icons.edit_outlined : Icons.visibility_outlined,
            ),
            onPressed: () {
              _flush();
              setState(() => _preview = !_preview);
            },
          ),
          const TodayButton(),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(SelaSpacing.lg),
              children: [
                Text(
                  l10n.rulesIntro,
                  style: text.bodyMedium?.copyWith(color: t.inkMuted),
                ),
                const SizedBox(height: SelaSpacing.xs),
                Text(
                  l10n.rulesUnderstoodCount(understood, rules.lines.length),
                  key: const ValueKey('rulesCount'),
                  style: text.labelLarge?.copyWith(color: t.brand),
                ),
                const SizedBox(height: SelaSpacing.lg),
                if (_preview)
                  rules.lines.isEmpty
                      ? Text(
                          l10n.rulesEmptyPreview,
                          style: TextStyle(color: t.inkMuted),
                        )
                      : RuleLinesPreview(
                          markdown: _controller.text,
                          rules: rules,
                        )
                else
                  TextField(
                    key: const ValueKey('rulesBody'),
                    controller: _controller,
                    onChanged: _onChanged,
                    minLines: 10,
                    maxLines: null,
                    keyboardType: TextInputType.multiline,
                    decoration: InputDecoration(hintText: l10n.rulesHint),
                  ),
              ],
            ),
    );
  }
}
