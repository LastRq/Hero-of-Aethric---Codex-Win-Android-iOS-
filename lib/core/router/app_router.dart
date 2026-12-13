import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/assess/presentation/assess_screen.dart';
import '../../features/calendar/presentation/calendar_screen.dart';
import '../../features/codex/presentation/codex_screen.dart';
import '../../features/codex_classes/presentation/codex_classes_screen.dart';
import '../../features/events/presentation/events_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/legal/presentation/legal_screen.dart';
import '../../features/map/presentation/aethric_map_screen.dart';
import '../../features/proofs/presentation/proofs_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/towers/presentation/towers_screen.dart';
import '../../shared/widgets/codex_shell.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/home',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return CodexMainShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (_, _) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/calendar',
                builder: (_, _) => const CalendarScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/towers',
                builder: (_, _) => const TowersScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/codex',
                builder: (_, state) => CodexScreen(
                  initialItemQuery: state.uri.queryParameters['item'],
                  initialCategory: state.uri.queryParameters['cat'],
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                builder: (_, _) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/events',
        builder: (_, _) => const EventsScreen(),
      ),
      GoRoute(
        path: '/proofs',
        builder: (_, state) => ProofsScreen(
          initialMaterial: state.uri.queryParameters['material'],
        ),
      ),
      GoRoute(
        path: '/assess',
        builder: (_, _) => const AssessScreen(),
      ),
      GoRoute(
        path: '/codex/classes',
        builder: (_, _) => const CodexClassesScreen(),
      ),
      GoRoute(
        path: '/map',
        builder: (_, _) => const AethricMapScreen(),
      ),
      GoRoute(
        path: '/legal',
        builder: (_, _) => const LegalScreen(),
      ),
    ],
  );
});
