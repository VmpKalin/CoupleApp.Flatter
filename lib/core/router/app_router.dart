import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:couples_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:couples_app/features/auth/presentation/screens/login_screen.dart';
import 'package:couples_app/features/auth/presentation/screens/register_screen.dart';
import 'package:couples_app/features/pairing/presentation/screens/pairing_screen.dart';
import 'package:couples_app/features/pairing/presentation/screens/create_pair_screen.dart';
import 'package:couples_app/features/pairing/presentation/screens/join_pair_screen.dart';
import 'package:couples_app/features/home/presentation/screens/home_screen.dart';
import 'package:couples_app/features/home/presentation/screens/more_screen.dart';
import 'package:couples_app/features/calendar/presentation/screens/calendar_screen.dart';
import 'package:couples_app/features/event_requests/presentation/screens/requests_screen.dart';
import 'package:couples_app/features/appreciation/presentation/screens/appreciation_screen.dart';
import 'package:couples_app/features/conflicts/presentation/screens/conflicts_screen.dart';
import 'package:couples_app/features/reminders/presentation/screens/reminders_screen.dart';
import 'package:couples_app/features/ai_ideas/presentation/screens/date_ideas_screen.dart';
import 'package:couples_app/features/home/presentation/screens/settings_screen.dart';

class AppRoutes {
  AppRoutes._();

  static const String login = '/login';
  static const String register = '/register';
  static const String pairing = '/pairing';
  static const String createPair = '/pairing/create';
  static const String joinPair = '/pairing/join';
  static const String calendar = '/calendar';
  static const String requests = '/requests';
  static const String homeFeed = '/home-feed';
  static const String appreciation = '/appreciation';
  static const String more = '/more';
  static const String conflicts = '/conflicts';
  static const String reminders = '/reminders';
  static const String aiIdeas = '/ai-ideas';
  static const String settings = '/settings';
}

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.calendar,
    debugLogDiagnostics: true,

    redirect: (context, state) {
      final isAuthenticated = authState.isAuthenticated;
      final hasPair = authState.isPaired;
      final isLoading = authState.isLoading;
      final currentPath = state.matchedLocation;

      if (isLoading || authState.status == AuthStatus.initial) {
        return null;
      }

      final isOnAuthPage =
          currentPath == AppRoutes.login || currentPath == AppRoutes.register;
      final isOnPairingPage = currentPath.startsWith('/pairing');

      if (!isAuthenticated) {
        return isOnAuthPage ? null : AppRoutes.login;
      }

      if (isOnAuthPage) {
        return hasPair ? AppRoutes.calendar : AppRoutes.pairing;
      }

      if (!hasPair && !isOnPairingPage) {
        return AppRoutes.pairing;
      }

      if (hasPair && isOnPairingPage) {
        return AppRoutes.calendar;
      }

      return null;
    },

    routes: [
      GoRoute(
        path: AppRoutes.login,
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        name: 'register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.pairing,
        name: 'pairing',
        builder: (context, state) => const PairingScreen(),
      ),
      GoRoute(
        path: AppRoutes.createPair,
        name: 'createPair',
        builder: (context, state) => const CreatePairScreen(),
      ),
      GoRoute(
        path: AppRoutes.joinPair,
        name: 'joinPair',
        builder: (context, state) => const JoinPairScreen(),
      ),

      // Sub-pages that open full-screen from "More"
      GoRoute(
        path: AppRoutes.conflicts,
        name: 'conflicts',
        builder: (context, state) => const ConflictsScreen(),
      ),
      GoRoute(
        path: AppRoutes.reminders,
        name: 'reminders',
        builder: (context, state) => const RemindersScreen(),
      ),
      GoRoute(
        path: AppRoutes.aiIdeas,
        name: 'aiIdeas',
        builder: (context, state) => const DateIdeasScreen(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        name: 'settings',
        builder: (context, state) => const SettingsScreen(),
      ),

      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            HomeScreen(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.calendar,
                name: 'calendar',
                pageBuilder: (context, state) => const NoTransitionPage(
                  child: CalendarScreen(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.requests,
                name: 'requests',
                pageBuilder: (context, state) => const NoTransitionPage(
                  child: RequestsScreen(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.homeFeed,
                name: 'homeFeed',
                pageBuilder: (context, state) => const NoTransitionPage(
                  child: HomeFeedScreen(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.appreciation,
                name: 'appreciation',
                pageBuilder: (context, state) => const NoTransitionPage(
                  child: AppreciationScreen(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.more,
                name: 'more',
                pageBuilder: (context, state) => const NoTransitionPage(
                  child: MoreScreen(),
                ),
              ),
            ],
          ),
        ],
      ),
    ],

    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              'Сторінку не знайдено',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              state.matchedLocation,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey,
                  ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go(AppRoutes.calendar),
              child: const Text('На головну'),
            ),
          ],
        ),
      ),
    ),
  );
});
