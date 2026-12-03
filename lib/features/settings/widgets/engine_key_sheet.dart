import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/ai_catalog.dart';
import '../../../core/ai_providers.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/editor_sheet.dart';
import '../../../data/services/byok_text_ai.dart';
import '../../../data/services/cloud_transcriber.dart';
import '../../../domain/entities/ai_endpoint.dart';
import '../../../domain/entities/ai_engine.dart';
import '../../../domain/parsing/parse_context.dart';
import '../../../domain/services/ai_key_store.dart';
import '../../../domain/services/ai_outcome.dart';
import 'voice_engine_test.dart';

/// What the key sheet saved: for a custom engine also where it lives.
class KeySheetResult {
  const KeySheetResult({this.baseUrl, this.model});

  final String? baseUrl;
  final String? model;
}

/// Asks for the key of [slot] (and, when [presets] is given, a custom
/// engine's address). Text engines get a model field and request test;
/// cloud voice engines get a short recording test. Saves the key; pops with a
/// [KeySheetResult] on Save, null on Cancel or after removing the key.
Future<KeySheetResult?> showEngineKeySheet(
  BuildContext context, {
  required String slot,
  required bool voice,
  List<CustomPreset>? presets,
  String? baseUrl,
  String? model,
  TextAiProvider? textProvider,
  VoiceAiProvider? voiceProvider,
  String? modelHint,
}) => showEditorSheet<KeySheetResult>(
  context,
  (_) => _EngineKeySheet(
    slot: slot,
    voice: voice,
    presets: presets,
    baseUrl: baseUrl,
    model: model,
    textProvider: textProvider,
    voiceProvider: voiceProvider,
    modelHint: modelHint,
  ),
);

class _EngineKeySheet extends ConsumerStatefulWidget {
  const _EngineKeySheet({
    required this.slot,
    required this.voice,
    required this.presets,
    required this.baseUrl,
    required this.model,
    required this.textProvider,
    required this.voiceProvider,
    required this.modelHint,
  });

  final String slot;
  final bool voice;
  final List<CustomPreset>? presets;
  final String? baseUrl;
  final String? model;
  final TextAiProvider? textProvider;
  final VoiceAiProvider? voiceProvider;
  final String? modelHint;

  @override
  ConsumerState<_EngineKeySheet> createState() => _EngineKeySheetState();
}

class _EngineKeySheetState extends ConsumerState<_EngineKeySheet> {
  final _key = TextEditingController();
  late final _url = TextEditingController(text: widget.baseUrl ?? '');
  late final _model = TextEditingController(text: widget.model ?? '');
  bool _hidden = true;
  bool _saving = false;
  bool _testing = false;
  String? _error;
  AiOutcome? _tested;
  int _revision = 0;

  void _changed(String _) => setState(() {
    _tested = null;
    _error = null;
    _revision++;
  });

  bool get _custom => widget.presets != null;

  @override
  void dispose() {
    _key.dispose();
    _url.dispose();
    _model.dispose();
    super.dispose();
  }

  bool _hasKey() =>
      ref.read(aiKeySlotsProvider).value?.contains(widget.slot) ?? false;

  bool _validate() {
    final l10n = AppLocalizations.of(context);
    final key = _key.text.trim();
    final url = _url.text.trim();
    if (_custom) {
      final uri = Uri.tryParse(url);
      if (uri == null ||
          !validAiEndpoint(uri, hasKey: key.isNotEmpty || _hasKey())) {
        setState(() => _error = l10n.aiKeyNeedsUrl);
        return false;
      }
      if (widget.voice && _model.text.trim().isEmpty) {
        setState(() => _error = l10n.aiKeyNeedsModel);
        return false;
      }
    } else if (key.isEmpty && !_hasKey()) {
      setState(() => _error = l10n.aiKeyNeedsKey);
      return false;
    }
    setState(() => _error = null);
    return true;
  }

  Future<void> _save() async {
    if (!_validate()) return;
    final l10n = AppLocalizations.of(context);
    final key = _key.text.trim();
    final url = _url.text.trim();
    setState(() => _saving = true);
    final keys = ref.read(aiKeySlotsProvider.notifier);
    final ok = key.isEmpty ? true : await keys.save(widget.slot, key);
    if (!mounted) return;
    if (!ok) {
      setState(() {
        _saving = false;
        _error = l10n.aiKeyNotSaved;
      });
      return;
    }
    ref.read(aiUsageProvider.notifier).clearProblem();
    ref.read(voiceStatusProvider.notifier).clear();
    final model = _model.text.trim();
    Navigator.of(context).pop(
      KeySheetResult(
        baseUrl: _custom ? url : null,
        model: model.isEmpty ? null : model,
      ),
    );
  }

  /// Sends one small request with what is typed (or the saved key).
  Future<void> _test() async {
    if (!_validate()) return;
    final provider = widget.textProvider!;
    setState(() {
      _testing = true;
      _tested = null;
      _error = null;
    });
    final typed = _key.text.trim();
    final model = _model.text.trim();
    final ai = ByokTextAi(
      choice: EngineChoice(
        provider,
        baseUrl: _custom ? _url.text.trim() : null,
        model: model.isEmpty ? null : model,
      ),
      keys: typed.isEmpty ? ref.read(aiKeyStoreProvider) : _OneKey(typed),
      transport: ref.read(aiTransportProvider),
    );
    final outcome = await ai.test(
      ParseContext(now: ref.read(clockProvider).now()),
    );
    if (!mounted) return;
    setState(() {
      _testing = false;
      _tested = outcome;
    });
  }

  Future<void> _remove() async {
    final ok = await ref.read(aiKeySlotsProvider.notifier).remove(widget.slot);
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop();
    } else {
      setState(() => _error = AppLocalizations.of(context).aiKeyNotRemoved);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    final name = AiCatalog.slotName(widget.slot);
    final keyUrl = AiCatalog.keyUrl(widget.slot);
    final hasKey =
        ref.watch(aiKeySlotsProvider).value?.contains(widget.slot) ?? false;
    final small = TextStyle(fontSize: 12.5, color: t.inkMuted);
    return EditorSheet(
      title: _custom ? l10n.aiKeyCustomTitle : l10n.aiKeyTitle(name),
      error: _error,
      onSave: _saving || _testing ? null : _save,
      children: [
        if (keyUrl != null)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              key: const ValueKey('aiKeyGet'),
              onPressed: () => launchUrl(
                Uri.parse(keyUrl),
                mode: LaunchMode.externalApplication,
              ),
              icon: const Icon(Icons.open_in_new, size: 18),
              label: Text(l10n.aiKeyGet(name)),
            ),
          ),
        if (widget.presets case final presets?) ...[
          Text(l10n.aiKeyStartFrom, style: small),
          const SizedBox(height: SelaSpacing.xs),
          Wrap(
            spacing: SelaSpacing.sm,
            children: [
              for (final p in presets)
                ActionChip(
                  key: ValueKey('aiPreset-${p.name}'),
                  label: Text(p.name),
                  onPressed: _testing
                      ? null
                      : () => setState(() {
                          _url.text = p.baseUrl;
                          _model.text = p.model;
                          _tested = null;
                          _revision++;
                        }),
                ),
            ],
          ),
          const SizedBox(height: SelaSpacing.md),
          TextField(
            enabled: !_testing,
            key: const ValueKey('aiKeyUrl'),
            controller: _url,
            onChanged: _changed,
            keyboardType: TextInputType.url,
            autocorrect: false,
            decoration: InputDecoration(labelText: l10n.aiKeyBaseUrl),
          ),
          const SizedBox(height: SelaSpacing.md),
        ],
        if (_custom || widget.textProvider != null) ...[
          TextField(
            enabled: !_testing,
            key: const ValueKey('aiKeyModel'),
            controller: _model,
            onChanged: _changed,
            autocorrect: false,
            decoration: InputDecoration(
              labelText: l10n.aiKeyModel,
              hintText: widget.modelHint,
            ),
          ),
          const SizedBox(height: SelaSpacing.md),
        ],
        TextField(
          enabled: !_testing,
          key: const ValueKey('aiKeyField'),
          controller: _key,
          onChanged: _changed,
          obscureText: _hidden,
          autocorrect: false,
          enableSuggestions: false,
          decoration: InputDecoration(
            labelText: _custom ? l10n.aiKeyFieldOptional : l10n.aiKeyField,
            helperText: hasKey ? l10n.aiKeySavedHint : null,
            suffixIcon: IconButton(
              tooltip: _hidden ? l10n.aiKeyShow : l10n.aiKeyHide,
              onPressed: () => setState(() => _hidden = !_hidden),
              icon: Icon(
                _hidden
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
              ),
            ),
          ),
        ),
        const SizedBox(height: SelaSpacing.sm),
        Text(
          widget.voice
              ? l10n.aiKeyPrivacyVoice(name)
              : l10n.aiKeyPrivacyText(name),
          style: small,
        ),
        if (widget.textProvider != null) ...[
          const SizedBox(height: SelaSpacing.sm),
          Row(
            children: [
              OutlinedButton(
                key: const ValueKey('aiKeyTest'),
                onPressed: _testing || _saving ? null : _test,
                child: Text(l10n.aiKeyTest),
              ),
              const SizedBox(width: SelaSpacing.md),
              Expanded(
                child: _testing
                    ? Text(l10n.aiKeyTesting, style: small)
                    : switch (_tested) {
                        null => const SizedBox.shrink(),
                        AiOutcome.ok => Text(
                          l10n.aiKeyTestOk,
                          key: const ValueKey('aiKeyTestResult'),
                          style: TextStyle(
                            color: t.success,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        final bad => Text(
                          switch (bad) {
                            AiOutcome.invalidKey => l10n.aiKeyTestInvalid,
                            AiOutcome.usedUp => l10n.aiKeyTestUsedUp,
                            _ => l10n.aiKeyTestFailed(name),
                          },
                          key: const ValueKey('aiKeyTestResult'),
                          style: TextStyle(
                            color: t.danger,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      },
              ),
            ],
          ),
        ],
        if (widget.voiceProvider case final provider?) ...[
          const SizedBox(height: SelaSpacing.sm),
          VoiceEngineTest(
            key: ValueKey(_revision),
            validate: _validate,
            onBusyChanged: (busy) => setState(() => _testing = busy),
            createTranscriber: () => CloudTranscriber(
              choice: EngineChoice(
                provider,
                baseUrl: _custom ? _url.text.trim() : null,
                model: _model.text.trim().isEmpty ? null : _model.text.trim(),
              ),
              keys: _key.text.trim().isEmpty
                  ? ref.read(aiKeyStoreProvider)
                  : _OneKey(_key.text.trim()),
              upload: ref.read(aiUploadProvider),
              postJson: ref.read(aiTransportProvider),
            ),
          ),
        ],
        if (hasKey)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              key: const ValueKey('aiKeyRemove'),
              style: TextButton.styleFrom(foregroundColor: t.danger),
              onPressed: _saving || _testing ? null : _remove,
              icon: const Icon(Icons.delete_outline),
              label: Text(l10n.aiKeyRemove),
            ),
          ),
      ],
    );
  }
}

/// A key store holding only the key being typed, for Test before Save.
class _OneKey implements AiKeyStore {
  const _OneKey(this._key);

  final String _key;

  @override
  Future<String?> read(String slot) async => _key;

  @override
  Future<bool> write(String slot, String key) async => false;

  @override
  Future<bool> delete(String slot) async => false;

  @override
  Future<bool> clear() async => false;
}
