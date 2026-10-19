import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/calendar/screens/calendar_screen.dart';
import '../features/money/screens/money_screen.dart';
import '../features/more/screens/more_screen.dart';
import '../features/notes/screens/notes_screen.dart';
import '../features/rules/screens/rules_screen.dart';
import '../features/schedule/screens/timetable_screen.dart';
import '../features/settings/screens/settings_screen.dart';
import '../features/someday/screens/someday_screen.dart';
import '../features/today/screens/today_screen.dart';
import 'widgets/app_shell.dart';

/// Route paths. Use these instead of string literals.
abstract final class AppRoutes {
  static const today = '/today';
  static const calendar = '/calendar';
  static const someday = '/someday';
  static const money = '/money';
  static const more = '/more';
  static const notes = '/more/notes';
  static const rules = '/more/rules';
  static const timetable = '/more/timetable';
  static const settings = '/more/settings';
}

/// Builds the app router: one branch per bottom-nav tab, each keeping its
/// own navigation stack.
GoRouter createRouter({String initialLocation = AppRoutes.today}) {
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
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [tab(AppRoutes.today, const TodayScreen())],
          ),
          StatefulShellBranch(
            routes: [tab(AppRoutes.calendar, const CalendarScreen())],
          ),
          StatefulShellBranch(
            routes: [tab(AppRoutes.someday, const SomedayScreen())],
          ),
          StatefulShellBranch(
            routes: [tab(AppRoutes.money, const MoneyScreen())],
          ),
          StatefulShellBranch(
            routes: [
              tab(AppRoutes.more, const MoreScreen(), [
                GoRoute(
                  path: 'notes',
                  builder: (context, state) => const NotesScreen(),
                ),
                GoRoute(
                  path: 'rules',
                  builder: (context, state) => const RulesScreen(),
                ),
                GoRoute(
                  path: 'timetable',
                  builder: (context, state) => const TimetableScreen(),
                ),
                GoRoute(
                  path: 'settings',
                  builder: (context, state) => const SettingsScreen(),
                ),
              ]),
            ],
          ),
        ],
      ),
    ],
  );
}

final routerProvider = Provider<GoRouter>((ref) {
  final router = createRouter();
  ref.onDispose(router.dispose);
  return router;
});
