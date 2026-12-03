import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ai_catalog.dart';
import '../../../core/ai_providers.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/editor_sheet.dart';
import '../../../domain/entities/ai_engine.dart';
import 'engine_key_sheet.dart';

/// Lets the user pick the text AI, then asks for its key when needed.
Future<void> pickTextEngine(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final current = ref.read(settingsProvider).value?.textAi;
  final keys = ref.read(aiKeySlotsProvider).value ?? const {};
  final picked = await _pick<TextAiProvider>(
    context,
    title: l10n.aiVoiceTextAi,
    subtitle: l10n.aiPickTextSub,
    noneLabel: l10n.aiPickSelaOnly,
    noneDetail: l10n.aiVoiceWorksOffline,
    current: current?.provider,
    options: [
      for (final p in TextAiProvider.values)
        _Option(
          p,
          AiCatalog.textName(p),
          _textDetail(l10n, p),
          p == TextAiProvider.custom ? null : keys.contains(textKeySlot(p)),
        ),
    ],
  );
  if (picked == null || !context.mounted) return;
  final notifier = ref.read(settingsProvider.notifier);
  final p = picked.provider;
  if (p == null) {
    await notifier.edit((s) => s.copyWith(textAi: null));
    return;
  }
  final slot = textKeySlot(p);
  final custom = p == TextAiProvider.custom;
  if (custom || !keys.contains(slot) || p == current?.provider) {
    final result = await showEngineKeySheet(
      context,
      slot: slot,
      voice: false,
      presets: custom ? AiCatalog.textPresets : null,
      baseUrl: custom ? current?.baseUrl : null,
      model: p == current?.provider ? current?.model : null,
      textProvider: p,
      modelHint: AiCatalog.defaultTextModel(p),
    );
    if (result == null) return;
    await notifier.edit(
      (s) => s.copyWith(
        textAi: EngineChoice(p, baseUrl: result.baseUrl, model: result.model),
      ),
    );
    return;
  }
  ref.read(aiUsageProvider.notifier).clearProblem();
  await notifier.edit((s) => s.copyWith(textAi: EngineChoice(p)));
}

/// Lets the user pick the voice AI, then asks for its key when needed.
Future<void> pickVoiceEngine(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final current = ref.read(settingsProvider).value?.voiceAi;
  final keys = ref.read(aiKeySlotsProvider).value ?? const {};
  final picked = await _pick<VoiceAiProvider>(
    context,
    title: l10n.aiPickVoiceTitle,
    subtitle: l10n.aiPickVoiceSub,
    noneLabel: l10n.aiVoicePhone,
    noneDetail: l10n.aiVoicePhoneOffline,
    current: current?.provider,
    options: [
      for (final p in VoiceAiProvider.values)
        _Option(
          p,
          AiCatalog.voiceName(p),
          _voiceDetail(l10n, p),
          p == VoiceAiProvider.custom ? null : keys.contains(voiceKeySlot(p)),
        ),
    ],
  );
  if (picked == null || !context.mounted) return;
  final notifier = ref.read(settingsProvider.notifier);
  final p = picked.provider;
  if (p == null) {
    await notifier.edit((s) => s.copyWith(voiceAi: null));
    return;
  }
  final slot = voiceKeySlot(p);
  final custom = p == VoiceAiProvider.custom;
  if (custom || !keys.contains(slot) || p == current?.provider) {
    final result = await showEngineKeySheet(
      context,
      slot: slot,
      voice: true,
      voiceProvider: p,
      presets: custom ? AiCatalog.voicePresets : null,
      baseUrl: custom ? current?.baseUrl : null,
      model: custom ? current?.model : null,
    );
    if (result == null) return;
    await notifier.edit(
      (s) => s.copyWith(
        voiceAi: EngineChoice(p, baseUrl: result.baseUrl, model: result.model),
      ),
    );
    return;
  }
  ref.read(voiceStatusProvider.notifier).clear();
  await notifier.edit((s) => s.copyWith(voiceAi: EngineChoice(p)));
}

String _textDetail(AppLocalizations l10n, TextAiProvider p) => switch (p) {
  TextAiProvider.gemini => l10n.aiProvGemini,
  TextAiProvider.openai => l10n.aiProvOpenAi,
  TextAiProvider.claude => l10n.aiProvClaude,
  TextAiProvider.openRouter => l10n.aiProvOpenRouter,
  TextAiProvider.custom => l10n.aiProvCustom,
};

String _voiceDetail(AppLocalizations l10n, VoiceAiProvider p) => switch (p) {
  VoiceAiProvider.elevenLabs => l10n.aiProvElevenLabs,
  VoiceAiProvider.openai => l10n.aiProvOpenAiVoice,
  VoiceAiProvider.groq => l10n.aiProvGroq,
  VoiceAiProvider.geminiAudio => l10n.aiProvGeminiAudio,
  VoiceAiProvider.custom => l10n.aiProvCustom,
};

class _Option<P extends Enum> {
  const _Option(this.provider, this.name, this.detail, this.keySet);

  final P provider;
  final String name;
  final String detail;

  /// Null when the option does not use a stored key (custom).
  final bool? keySet;
}

/// What the picker returned: a provider, or null for "none".
class _Picked<P extends Enum> {
  const _Picked(this.provider);

  final P? provider;
}

Future<_Picked<P>?> _pick<P extends Enum>(
  BuildContext context, {
  required String title,
  required String subtitle,
  required String noneLabel,
  required String noneDetail,
  required P? current,
  required List<_Option<P>> options,
}) => showEditorSheet<_Picked<P>>(context, (context) {
  final l10n = AppLocalizations.of(context);
  final t = SelaTokens.of(context);
  Widget group(String text) => Padding(
    padding: const EdgeInsets.fromLTRB(0, SelaSpacing.md, 0, SelaSpacing.xs),
    child: Text(
      text,
      style: SelaType.display(13, color: t.inkMuted, tracking: 1.4),
    ),
  );
  Widget tile({
    required Key key,
    required bool selected,
    required String name,
    required String detail,
    required _Picked<P> value,
    Widget? trailing,
  }) => ListTile(
    key: key,
    contentPadding: EdgeInsets.zero,
    leading: Icon(
      selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
      color: selected ? t.brand : t.inkMuted,
    ),
    title: Text(name),
    subtitle: Text(detail),
    trailing: trailing,
    onTap: () => Navigator.of(context).pop(value),
  );
  return SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(
      SelaSpacing.xl,
      0,
      SelaSpacing.xl,
      SelaSpacing.xl,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        Text(subtitle, style: TextStyle(color: t.inkMuted)),
        group(l10n.aiGroupNoKey),
        tile(
          key: const ValueKey('engine-none'),
          selected: current == null,
          name: noneLabel,
          detail: noneDetail,
          value: _Picked<P>(null),
        ),
        group(l10n.aiGroupYourKey),
        for (final o in options)
          tile(
            key: ValueKey('engine-${o.provider.name}'),
            selected: current == o.provider,
            name: o.name,
            detail: o.detail,
            value: _Picked<P>(o.provider),
            trailing: o.keySet == null
                ? const Icon(Icons.chevron_right)
                : Text(
                    o.keySet! ? l10n.aiTagKeySet : l10n.aiTagNoKey,
                    style: SelaType.display(
                      12,
                      color: o.keySet! ? t.success : t.inkMuted,
                      tracking: 1,
                    ),
                  ),
          ),
      ],
    ),
  );
});
