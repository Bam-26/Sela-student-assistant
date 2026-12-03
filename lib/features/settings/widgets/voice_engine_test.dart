import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ai_providers.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../data/services/cloud_transcriber.dart';
import '../../../data/services/cloud_voice_input.dart';
import '../../../domain/services/ai_outcome.dart';

/// Tests the draft key and engine with an actual, at most five-second
/// clip. A successful transcript proves transcription works; nothing is
/// saved or sent to the planner. Closing this sheet discards the clip.
class VoiceEngineTest extends ConsumerStatefulWidget {
  const VoiceEngineTest({
    super.key,
    required this.validate,
    required this.createTranscriber,
    required this.onBusyChanged,
  });

  final bool Function() validate;
  final CloudTranscriber Function() createTranscriber;
  final ValueChanged<bool> onBusyChanged;

  @override
  ConsumerState<VoiceEngineTest> createState() => _VoiceEngineTestState();
}

class _VoiceEngineTestState extends ConsumerState<VoiceEngineTest>
    with WidgetsBindingObserver {
  CloudVoiceInput? _voice;
  bool _busy = false;
  bool _sending = false;
  bool _starting = false;
  String? _transcript;
  AiOutcome? _outcome;
  bool _noMic = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_voice?.cancel());
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_busy ||
        (state != AppLifecycleState.paused &&
            state != AppLifecycleState.detached)) {
      return;
    }
    unawaited(_voice?.cancel());
    _finish();
  }

  void _finish() {
    if (!mounted) return;
    setState(() {
      _busy = false;
      _sending = false;
      _starting = false;
    });
    widget.onBusyChanged(false);
  }

  Future<void> _test() async {
    if (_busy) return;
    if (!widget.validate()) return;
    setState(() {
      _busy = true;
      _starting = true;
      _transcript = null;
      _outcome = null;
      _noMic = false;
    });
    widget.onBusyChanged(true);
    final voice = CloudVoiceInput(
      recorder: ref.read(audioRecorderProvider),
      transcriber: widget.createTranscriber(),
      maxLength: const Duration(seconds: 5),
      onReport: (outcome, _) => _outcome = outcome,
    );
    _voice = voice;
    final started = await voice.start(
      localeId: ref.read(settingsProvider).value?.voiceLocale,
      onText: (text, _) => _transcript = text,
      onFailed: () => _outcome ??= AiOutcome.failed,
      onDone: _finish,
    );
    if (!mounted) return;
    setState(() => _starting = false);
    if (started) return;
    _noMic = true;
    _finish();
  }

  Future<void> _stop() async {
    setState(() => _sending = true);
    await _voice?.stop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = SelaTokens.of(context);
    final result = _noMic
        ? l10n.inputMicUnavailable
        : switch (_outcome) {
            AiOutcome.ok => _transcript,
            AiOutcome.invalidKey => l10n.aiKeyTestInvalid,
            AiOutcome.usedUp => l10n.aiKeyTestUsedUp,
            AiOutcome.failed => l10n.aiVoiceTestFailed,
            null => null,
          };
    return PopScope<Object?>(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) unawaited(_voice?.cancel());
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.aiVoiceTestHint,
            style: TextStyle(fontSize: 12.5, color: t.inkMuted),
          ),
          OutlinedButton.icon(
            key: ValueKey(_busy ? 'voiceTestStop' : 'aiKeyTest'),
            onPressed: _sending || _starting ? null : (_busy ? _stop : _test),
            icon: Icon(_busy ? Icons.stop : Icons.mic_none),
            label: Text(_busy ? l10n.inputMicStop : l10n.aiKeyTest),
          ),
          if (_busy)
            Text(_sending ? l10n.aiKeyTesting : l10n.inputListeningTapStop),
          if (!_busy && result != null)
            Text(
              result,
              key: const ValueKey('aiKeyTestResult'),
              style: TextStyle(
                color: _outcome == AiOutcome.ok ? t.success : t.danger,
              ),
            ),
        ],
      ),
    );
  }
}
