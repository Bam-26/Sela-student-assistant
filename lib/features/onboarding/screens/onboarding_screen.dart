import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/providers.dart';
import '../../../core/router.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/sela_mascot.dart';
import '../../../domain/entities/app_settings.dart';
import '../../../domain/entities/semester.dart';
import '../../../domain/entities/time_types.dart';
import '../../../domain/importers/timetable_import.dart';
import '../../briefing/providers.dart';
import '../../schedule/widgets/import_flow.dart';
import '../../settings/widgets/data_settings.dart';
import '../widgets/about_you_step.dart';
import '../widgets/intro_step.dart';
import '../widgets/last_touches_step.dart';
import '../widgets/onboarding_step.dart';
import '../widgets/semester_step.dart';
import '../widgets/timetable_step.dart';

/// First-launch setup (SPEC F1) in 4 steps: what Sela does, about you, your
/// semester + timetable, last touches. Values are kept in a draft and saved
/// on finish (the semester and an import are saved as soon as the timetable
/// is imported, since classes need their semester).
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  static const _stepCount = 4;

  final _pages = PageController();
  final _name = TextEditingController();
  int _step = 0;
  late AppSettings _settings;
  late Semester _semester;
  TimetableImportPlan? _imported;
  bool _manual = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _settings = ref.read(settingsProvider).value ?? const AppSettings();
    _name.text = _settings.name;
    final today = LocalDate.fromDateTime(ref.read(clockProvider).now());
    _semester = Semester(
      id: ref.read(idGeneratorProvider)(),
      name: '',
      week1Monday: today.mondayOfWeek,
      isActive: true,
    );
    ref.read(scheduleRepositoryProvider).getActiveSemester().then((active) {
      if (active != null && mounted) setState(() => _semester = active);
    });
  }

  @override
  void dispose() {
    _pages.dispose();
    _name.dispose();
    super.dispose();
  }

  Semester _semesterToSave(AppLocalizations l10n) => _semester.copyWith(
    name: _semester.name.isEmpty ? l10n.semesterDefaultName : _semester.name,
    isActive: true,
  );

  void _go(int step) {
    FocusScope.of(context).unfocus();
    setState(() => _step = step);
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduce) {
      _pages.jumpToPage(step);
    } else {
      _pages.animateToPage(
        step,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Future<void> _import() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      final plan = await pickAndImportXmum(context, ref, _semesterToSave(l10n));
      if (plan == null || !mounted) return;
      final (days, added) = studyDaysAfterImport(
        _settings.studyDays,
        plan.weekdays,
      );
      setState(() {
        _settings = _settings.copyWith(studyDays: days);
        _imported = plan;
        _manual = false;
      });
      showImportResult(context, plan, added);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Restoring a backup replaces onboarding: go straight to Today. A restore
  /// can trigger the router gate, which disposes this screen, so everything
  /// after it goes through the container rather than `ref`.
  Future<void> _restore() async {
    final container = ProviderScope.containerOf(context, listen: false);
    final router = GoRouter.of(context);
    setState(() => _busy = true);
    try {
      if (!await importBackupFlow(context, ref)) return;
      final restored = await container.read(settingsProvider.future);
      if (!restored.onboardingDone) {
        await container
            .read(settingsProvider.notifier)
            .save(restored.copyWith(onboardingDone: true));
      }
      await container.read(notificationSchedulerProvider).requestPermission();
      container.invalidate(notificationPermissionProvider);
      router.go(AppRoutes.today);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _finish() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    final router = GoRouter.of(context);
    await ref
        .read(scheduleRepositoryProvider)
        .saveSemester(_semesterToSave(l10n));
    await ref
        .read(settingsProvider.notifier)
        .save(
          _settings.copyWith(name: _name.text.trim(), onboardingDone: true),
        );
    // Android 13+ asks for the notification permission here (SPEC F9).
    await ref.read(notificationSchedulerProvider).requestPermission();
    ref.invalidate(notificationPermissionProvider);
    router.go(_manual ? AppRoutes.timetable : AppRoutes.today);
  }

  void _forward() {
    if (_step == _stepCount - 1) {
      _finish();
    } else {
      _go(_step + 1);
    }
  }

  void _setSettings(AppSettings value) => setState(() => _settings = value);

  String? _importSummary(AppLocalizations l10n) {
    final plan = _imported;
    if (plan == null) return null;
    return l10n.onbImportSummary(
      l10n.onbCourseCount(plan.courses.length),
      l10n.onbClassCount(plan.sessions.length),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final mood = SelaMood.forTime(ref.watch(clockProvider).now());
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_busy) _go(_step - 1);
      },
      child: Scaffold(
        bottomNavigationBar: _bottomBar(l10n),
        body: SafeArea(
          child: Column(
            children: [
              _topBar(l10n),
              Expanded(
                child: PageView(
                  controller: _pages,
                  physics: const NeverScrollableScrollPhysics(),
                  children: _buildSteps(l10n, mood),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _topBar(AppLocalizations l10n) {
    final t = SelaTokens.of(context);
    final label = l10n.onboardingProgress(_step + 1, _stepCount);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        SelaSpacing.sm,
        SelaSpacing.xs,
        SelaSpacing.sm,
        0,
      ),
      child: Column(
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Row(
              children: [
                if (_step > 0)
                  TextButton(
                    key: const ValueKey('onboardingBack'),
                    onPressed: _busy ? null : () => _go(_step - 1),
                    child: Text(l10n.actionBack),
                  ),
                Expanded(
                  child: ExcludeSemantics(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: Theme.of(
                        context,
                      ).textTheme.labelMedium?.copyWith(color: t.inkMuted),
                    ),
                  ),
                ),
                if (_step > 0)
                  TextButton(
                    key: const ValueKey('onboardingSkip'),
                    onPressed: _busy ? null : _forward,
                    child: Text(l10n.actionSkip),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: SelaSpacing.lg),
            child: StepProgress(
              count: _stepCount,
              index: _step,
              label: label,
            ),
          ),
        ],
      ),
    );
  }

  Widget _bottomBar(AppLocalizations l10n) {
    final last = _step == _stepCount - 1;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          SelaSpacing.xl,
          SelaSpacing.sm,
          SelaSpacing.xl,
          SelaSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FilledButton(
              key: const ValueKey('onboardingNext'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              onPressed: _busy ? null : _forward,
              child: _busy && last
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(switch (_step) {
                      0 => l10n.onbStart,
                      _ when last => l10n.onbFinish,
                      _ => l10n.actionNext,
                    }),
            ),
            if (_step == 0) ...[
              const SizedBox(height: SelaSpacing.xs),
              TextButton(
                key: const ValueKey('onbRestore'),
                onPressed: _busy ? null : _restore,
                child: Text(l10n.onbRestore),
              ),
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _buildSteps(AppLocalizations l10n, SelaMood mood) => [
    IntroStep(mood: mood),
    AboutYouStep(
      mood: mood,
      name: _name,
      settings: _settings,
      onChanged: _setSettings,
    ),
    SemesterStep(
      key: ValueKey(_semester.id),
      mood: mood,
      initial: _semester,
      onChanged: (s) => _semester = s,
      timetable: TimetableOptions(
        importing: _busy,
        importSummary: _importSummary(l10n),
        manual: _manual,
        onImport: _import,
        onManualChanged: (manual) => setState(() => _manual = manual),
      ),
    ),
    LastTouchesStep(
      mood: mood,
      settings: _settings,
      onChanged: _setSettings,
    ),
  ];
}
