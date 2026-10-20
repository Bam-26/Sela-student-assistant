import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/providers.dart';
import '../../../core/router.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/pickers.dart';
import '../../../core/widgets/sela_mascot.dart';
import '../../../domain/entities/app_settings.dart';
import '../../../domain/entities/semester.dart';
import '../../../domain/entities/time_types.dart';
import '../../../domain/importers/timetable_import.dart';
import '../../briefing/providers.dart';
import '../../schedule/widgets/import_flow.dart';
import '../../schedule/widgets/semester_form.dart';
import '../widgets/onboarding_step.dart';
import '../widgets/timetable_step.dart';

/// First-launch setup (SPEC F1): welcome, name, study days, active hours,
/// semester, timetable, briefing times, currency. Values are kept in a
/// draft and saved on finish (the semester and an import are saved as soon
/// as the timetable is imported, since classes need their semester).
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  static const _stepCount = 8;
  static const _timetableStep = 5;

  final _pages = PageController();
  final _name = TextEditingController();
  int _step = 0;
  late AppSettings _settings;
  late Semester _semester;
  int? _importedCount;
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
        _importedCount = plan.sessions.length;
        _manual = false;
      });
      showImportResult(context, plan, added);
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final mood = SelaMood.forTime(ref.watch(clockProvider).now());
    final last = _step == _stepCount - 1;
    final nextLabel = switch (_step) {
      0 => l10n.onbStart,
      _timetableStep when _importedCount == null && !_manual => l10n.actionSkip,
      _ when last => l10n.onbFinish,
      _ => l10n.actionNext,
    };
    return Scaffold(
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            SelaSpacing.xl,
            0,
            SelaSpacing.xl,
            SelaSpacing.lg,
          ),
          child: Row(
            children: [
              if (_step > 0)
                TextButton(
                  onPressed: _busy ? null : () => _go(_step - 1),
                  child: Text(l10n.actionBack),
                ),
              const Spacer(),
              FilledButton(
                key: const ValueKey('onboardingNext'),
                onPressed: _busy
                    ? null
                    : last
                    ? _finish
                    : () => _go(_step + 1),
                child: Text(nextLabel),
              ),
            ],
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: SelaSpacing.lg),
            ProgressDots(
              count: _stepCount,
              index: _step,
              label: l10n.onboardingProgress(_step + 1, _stepCount),
            ),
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
    );
  }

  List<Widget> _buildSteps(AppLocalizations l10n, SelaMood mood) => [
    OnboardingStep(
      title: l10n.onbWelcomeTitle,
      body: l10n.onbWelcomeBody,
      mood: mood,
      bigMascot: true,
    ),
    OnboardingStep(
      title: l10n.onbNameTitle,
      mood: mood,
      child: TextField(
        key: const ValueKey('onboardingName'),
        controller: _name,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(hintText: l10n.onbNameHint),
      ),
    ),
    OnboardingStep(
      title: l10n.onbStudyDaysTitle,
      body: l10n.onbStudyDaysBody,
      mood: mood,
      child: StudyDaysPicker(
        selected: _settings.studyDays,
        onChanged: (days) =>
            setState(() => _settings = _settings.copyWith(studyDays: days)),
      ),
    ),
    OnboardingStep(
      title: l10n.onbHoursTitle,
      body: l10n.onbHoursBody,
      mood: mood,
      child: Column(
        children: [
          TimeOfDayTile(
            label: l10n.labelFrom,
            minutes: _settings.activeStartMinutes,
            onChanged: (m) => setState(
              () => _settings = _settings.copyWith(activeStartMinutes: m),
            ),
          ),
          TimeOfDayTile(
            label: l10n.labelTo,
            minutes: _settings.activeEndMinutes,
            onChanged: (m) => setState(
              () => _settings = _settings.copyWith(activeEndMinutes: m),
            ),
          ),
        ],
      ),
    ),
    OnboardingStep(
      title: l10n.onbSemesterTitle,
      mood: mood,
      child: SemesterForm(
        key: ValueKey(_semester.id),
        initial: _semester,
        onChanged: (s) => _semester = s,
      ),
    ),
    TimetableStep(
      mood: mood,
      importing: _busy,
      importedCount: _importedCount,
      manual: _manual,
      onImport: _import,
      onManual: () => setState(() => _manual = true),
    ),
    OnboardingStep(
      title: l10n.onbBriefingTitle,
      body: l10n.onbBriefingBody,
      mood: mood,
      child: Column(
        children: [
          TimeOfDayTile(
            label: l10n.briefingMorning,
            icon: Icons.wb_sunny_outlined,
            minutes: _settings.morningBriefingMinutes,
            onChanged: (m) => setState(
              () => _settings = _settings.copyWith(morningBriefingMinutes: m),
            ),
          ),
          TimeOfDayTile(
            label: l10n.briefingTomorrow,
            icon: Icons.nightlight_outlined,
            minutes: _settings.tomorrowSummaryMinutes,
            onChanged: (m) => setState(
              () => _settings = _settings.copyWith(tomorrowSummaryMinutes: m),
            ),
          ),
        ],
      ),
    ),
    OnboardingStep(
      title: l10n.onbCurrencyTitle,
      mood: mood,
      child: CurrencyPicker(
        value: _settings.currency,
        onChanged: (c) =>
            setState(() => _settings = _settings.copyWith(currency: c)),
      ),
    ),
  ];
}
