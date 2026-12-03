import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../domain/engines/inbox_queries.dart';
import '../domain/entities/time_types.dart';
import '../features/calendar/screens/calendar_screen.dart';
import '../features/calendar/screens/day_screen.dart';
import '../features/inbox/screens/inbox_screen.dart';
import '../features/money/screens/money_screen.dart';
import '../features/money/screens/transactions_screen.dart';
import '../features/notes/screens/note_editor_screen.dart';
import '../features/notes/screens/notes_screen.dart';
import '../features/onboarding/screens/onboarding_screen.dart';
import '../features/rules/screens/rules_screen.dart';
import '../features/schedule/screens/course_screen.dart';
import '../features/schedule/screens/timetable_screen.dart';
import '../features/search/screens/search_screen.dart';
import '../features/settings/screens/ai_voice_screen.dart';
import '../features/settings/screens/settings_screen.dart';
import '../features/today/screens/today_screen.dart';
import '../features/wishlist/screens/wishlist_screen.dart';
import 'providers.dart';
import 'widgets/app_shell.dart';
import 'widgets/splash_screen.dart';

/// Route paths. Use these instead of string literals.
abstract final class AppRoutes {
  static const today = '/today';
  static const calendar = '/calendar';
  static const someday = '/someday';
  static const money = '/money';

  /// Full transaction history, pushed over the tabs from Money.
  static const transactions = '/transactions';
  static const more = '/more';

  /// Secondary pages retain their legacy paths.
  static const notes = more;
  static const rules = '/more/rules';
  static const timetable = '/more/timetable';
  static const settings = '/more/settings';
  static const aiVoice = '/more/settings/ai';
  static const tasks = '/tasks';
  static const inbox = tasks;
  static const inboxUndated = '/tasks?filter=undated';
  static const search = '/more/search';
  static const onboarding = '/onboarding';

  /// Shown while settings load, before the onboarding gate can decide.
  static const splash = '/splash';

  static const newNote = '/more/notes/new';

  static String course(String id) =>
      '/more/timetable/course/${Uri.encodeComponent(id)}';
  static String note(String id) => '/more/notes/${Uri.encodeComponent(id)}';

  /// The Day page of [date]: `/day/yyyy-mm-dd`.
  static String day(LocalDate date) => '/day/${date.toIso()}';
}

/// Whether onboarding is finished: null while unknown (settings loading).
typedef OnboardingGate = bool? Function();

/// Where the onboarding gate sends [location] (null = stay).
String? onboardingRedirect(bool? done, String location) {
  final atGate =
      location == AppRoutes.onboarding || location == AppRoutes.splash;
  if (done == null) return null;
  if (!done) {
    return location == AppRoutes.onboarding ? null : AppRoutes.onboarding;
  }
  return atGate ? AppRoutes.today : null;
}

/// Builds the app router: one branch per bottom-nav tab, each keeping its
/// own navigation stack. With a [gate], users who have not finished
/// onboarding are sent to it (re-evaluated when [refresh] fires).
GoRouter createRouter({
  String initialLocation = AppRoutes.today,
  OnboardingGate? gate,
  Listenable? refresh,
}) {
  GoRoute tab(
    String path,
    Widget screen, [
    List<RouteBase> routes = const [],
  ]) => GoRoute(
    path: path,
    pageBuilder: (context, state) => NoTransitionPage(child: screen),
    routes: routes,
  );

  return GoRouter(
    initialLocation: initialLocation,
    refreshListenable: refresh,
    redirect: gate == null
        ? null
        : (context, state) => onboardingRedirect(gate(), state.matchedLocation),
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.transactions,
        builder: (context, state) => const TransactionsScreen(),
      ),
      GoRoute(
        path: '/day/:date',
        builder: (context, state) =>
            DayScreen(date: _parseDate(state.pathParameters['date'])),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              tab(AppRoutes.today, const TodayScreen()),
              tab(AppRoutes.someday, const WishlistScreen()),
              tab(AppRoutes.notes, const NotesScreen(), [
                GoRoute(
                  path: 'inbox',
                  redirect: (context, state) => Uri(
                    path: AppRoutes.tasks,
                    queryParameters: state.uri.queryParameters.isEmpty
                        ? null
                        : state.uri.queryParameters,
                  ).toString(),
                ),
                GoRoute(
                  path: 'search',
                  builder: (context, state) => const SearchScreen(),
                ),
                GoRoute(
                  path: 'notes',
                  redirect: (context, state) => AppRoutes.notes,
                ),
                GoRoute(
                  path: 'notes/new',
                  builder: (context, state) => const NoteEditorScreen(),
                ),
                GoRoute(
                  path: 'notes/:id',
                  builder: (context, state) =>
                      NoteEditorScreen(noteId: state.pathParameters['id']),
                ),
                GoRoute(
                  path: 'rules',
                  builder: (context, state) => const RulesScreen(),
                ),
                GoRoute(
                  path: 'timetable',
                  builder: (context, state) => const TimetableScreen(),
                  routes: [
                    GoRoute(
                      path: 'course/:id',
                      builder: (context, state) =>
                          CourseScreen(courseId: state.pathParameters['id']!),
                    ),
                  ],
                ),
                GoRoute(
                  path: 'settings',
                  builder: (context, state) => const SettingsScreen(),
                  routes: [
                    GoRoute(
                      path: 'ai',
                      builder: (context, state) => const AiVoiceScreen(),
                    ),
                  ],
                ),
              ]),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.tasks,
                pageBuilder: (context, state) => NoTransitionPage(
                  key: state.pageKey,
                  child: InboxScreen(
                    initialFilter:
                        state.uri.queryParameters['filter'] == 'undated'
                        ? InboxFilter.undated
                        : InboxFilter.open,
                  ),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [tab(AppRoutes.calendar, const CalendarScreen())],
          ),
          StatefulShellBranch(
            routes: [tab(AppRoutes.money, const MoneyScreen())],
          ),
        ],
      ),
    ],
  );
}

/// A `yyyy-mm-dd` path segment; null (= today) when malformed.
LocalDate? _parseDate(String? iso) {
  try {
    return iso == null ? null : LocalDate.parse(iso);
  } on FormatException {
    return null;
  }
}

/// The app router, gated by `AppSettings.onboardingDone`. Starts on the
/// splash screen until settings have loaded.
final routerProvider = Provider<GoRouter>(buildAppRouter);

GoRouter buildAppRouter(Ref ref, {String initialLocation = AppRoutes.splash}) {
  final refresh = ValueNotifier(0);
  ref.listen(settingsProvider, (_, _) => refresh.value++);
  final router = createRouter(
    initialLocation: initialLocation,
    refresh: refresh,
    gate: () {
      final settings = ref.read(settingsProvider);
      if (settings.hasError) return true; // never lock the user out
      return settings.value?.onboardingDone;
    },
  );
  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
}
