import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ai_catalog.dart';
import '../../../core/ai_providers.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/today_button.dart';
import '../../../domain/entities/ai_engine.dart';
import '../../../domain/services/ai_outcome.dart';
import '../widgets/engine_picker_sheet.dart';
import '../widgets/settings_box.dart';
import '../widgets/voice_quota_line.dart';
import 'terms_screen.dart';

/// Settings → AI & Voice: what Sela uses right now, and the user's own
/// text and voice AI (bring your own key). Sela works fully without them.
class AiVoiceScreen extends ConsumerWidget {
  const AiVoiceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    final settings = ref.watch(settingsProvider).value;
    final keys = ref.watch(aiKeySlotsProvider).value ?? const <String>{};
    final text = settings?.textAi;
    final voice = settings?.voiceAi;
    final textStatus = textEngineStatus(text, keys);
    final voiceStatus = voiceEngineStatus(voice, keys);
    final textName = text == null ? null : AiCatalog.textName(text.provider);
    final voiceName = voice == null
        ? null
        : AiCatalog.voiceName(voice.provider);
    final usage = ref.watch(aiUsageProvider);
    final textOn =
        textStatus == EngineStatus.ready &&
        (settings?.aiEnabled ?? true) &&
        usage.problem == null;
    final voiceProblem = ref.watch(voiceStatusProvider).problem;
    final voiceOn = voiceStatus == EngineStatus.ready && voiceProblem == null;

    SettingsBoxRow engineRow({
      required Key key,
      required IconData icon,
      required String label,
      required EngineStatus status,
      required String? name,
      required String hint,
      required VoidCallback onTap,
      String? detail,
      String? problem,
      Widget? extra,
    }) => switch (status) {
      EngineStatus.off => SettingsBoxRow(
        key: key,
        icon: icon,
        tone: RowTone.off,
        label: label,
        title: l10n.aiVoiceNotSet,
        detail: hint,
        action: l10n.aiVoiceAdd,
        onTap: onTap,
      ),
      EngineStatus.needsKey => SettingsBoxRow(
        key: key,
        icon: icon,
        tone: RowTone.problem,
        label: label,
        title: name!,
        stamp: l10n.aiStampNeedsKey,
        stampColor: t.danger,
        action: l10n.aiVoiceFix,
        onTap: onTap,
      ),
      EngineStatus.ready when problem != null => SettingsBoxRow(
        key: key,
        icon: icon,
        tone: RowTone.problem,
        label: label,
        title: name!,
        detail: detail,
        extra: extra,
        stamp: problem,
        stampColor: t.danger,
        action: l10n.aiVoiceFix,
        onTap: onTap,
      ),
      EngineStatus.ready => SettingsBoxRow(
        key: key,
        icon: icon,
        label: label,
        title: name!,
        detail: detail,
        extra: extra,
        stamp: l10n.aiStampActive,
        action: l10n.aiVoiceChange,
        onTap: onTap,
      ),
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.aiVoiceTitle),
        actions: const [TodayButton()],
      ),
      body: ListView(
        padding: const EdgeInsets.all(SelaSpacing.lg),
        children: [
          Text(l10n.aiVoiceIntro, style: TextStyle(color: t.inkMuted)),
          const SizedBox(height: SelaSpacing.md),
          SettingsBox(
            title: l10n.aiVoiceRightNow,
            children: [
              SettingsBoxRow(
                key: const ValueKey('aiNowTyping'),
                icon: Icons.keyboard_alt_outlined,
                label: l10n.aiVoiceTyping,
                title: textOn
                    ? l10n.aiVoiceTypingWith(textName!)
                    : l10n.aiVoiceTypingLocal,
                detail: textOn
                    ? l10n.aiVoiceOfflineSelaAlone
                    : switch (usage.problem) {
                        AiOutcome.invalidKey => l10n.aiNowKeyRejected(
                          textName ?? '',
                        ),
                        AiOutcome.usedUp => l10n.aiNowUsedUp(textName ?? ''),
                        _ => l10n.aiVoiceWorksOffline,
                      },
              ),
              SettingsBoxRow(
                key: const ValueKey('aiNowVoice'),
                icon: Icons.mic_none,
                label: l10n.aiVoiceVoice,
                title: voiceOn ? voiceName! : l10n.aiVoicePhone,
                detail: voiceOn
                    ? l10n.aiVoicePhoneBackup
                    : switch (voiceProblem) {
                        AiOutcome.invalidKey => l10n.aiNowKeyRejected(
                          voiceName ?? '',
                        ),
                        AiOutcome.usedUp => l10n.aiNowUsedUp(voiceName ?? ''),
                        AiOutcome.failed => l10n.aiKeyTestFailed(
                          voiceName ?? '',
                        ),
                        _ => l10n.aiVoicePhoneOffline,
                      },
              ),
            ],
          ),
          const SizedBox(height: SelaSpacing.lg),
          SettingsBox(
            title: l10n.aiVoiceSmarter,
            children: [
              engineRow(
                key: const ValueKey('aiTextRow'),
                icon: Icons.auto_awesome_outlined,
                label: l10n.aiVoiceTextAi,
                status: textStatus,
                name: textName,
                hint: l10n.aiVoiceTextHint,
                detail: usage.requests > 0
                    ? l10n.aiUsageToday(usage.requests)
                    : null,
                problem: switch (usage.problem) {
                  AiOutcome.invalidKey => l10n.aiStampKeyInvalid,
                  AiOutcome.usedUp => l10n.aiStampUsedUp,
                  _ => null,
                },
                onTap: () => pickTextEngine(context, ref),
              ),
              engineRow(
                key: const ValueKey('aiVoiceRow'),
                icon: Icons.graphic_eq,
                label: l10n.aiVoiceVoiceAi,
                status: voiceStatus,
                name: voiceName,
                hint: l10n.aiVoiceVoiceHint,
                extra: const VoiceQuotaLine(),
                problem: switch (voiceProblem) {
                  AiOutcome.invalidKey => l10n.aiStampKeyInvalid,
                  AiOutcome.usedUp => l10n.aiStampUsedUp,
                  _ => null,
                },
                onTap: () => pickVoiceEngine(context, ref),
              ),
            ],
          ),
          const SizedBox(height: SelaSpacing.lg),
          Text(l10n.aiVoiceLanguage, style: TextStyle(color: t.inkMuted)),
          const SizedBox(height: SelaSpacing.sm),
          SegmentedButton<String>(
            key: const ValueKey('voiceLanguage'),
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: '',
                label: Text(l10n.aiVoiceLangPhone, maxLines: 1),
              ),
              ButtonSegment(value: 'id_ID', label: Text(l10n.aiVoiceLangId)),
              ButtonSegment(value: 'en_US', label: Text(l10n.aiVoiceLangEn)),
            ],
            selected: {settings?.voiceLocale ?? ''},
            onSelectionChanged: (picked) => ref
                .read(settingsProvider.notifier)
                .edit(
                  (s) => s.copyWith(
                    voiceLocale: picked.first.isEmpty ? null : picked.first,
                  ),
                ),
          ),
          const SizedBox(height: SelaSpacing.sm),
          Text(switch (settings?.voiceLocale) {
            'id_ID' => l10n.aiVoiceIdHint,
            'en_US' => l10n.aiVoiceEnHint,
            _ => l10n.aiVoiceAutoHint,
          }, style: TextStyle(fontSize: 12, color: t.inkMuted)),
          const SizedBox(height: SelaSpacing.md),
          Text(
            l10n.aiVoiceFooter,
            style: TextStyle(fontSize: 12.5, color: t.inkMuted),
          ),
          const SizedBox(height: SelaSpacing.md),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton(
              key: const ValueKey('aiVoiceTerms'),
              onPressed: () => TermsScreen.open(context),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: t.ink),
                backgroundColor: t.surface,
                minimumSize: const Size(double.infinity, 55),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.shield_outlined, size: 19),
                  const SizedBox(width: 11),
                  Expanded(child: Text(l10n.termsTitle)),
                  const Icon(Icons.chevron_right, size: 18),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
