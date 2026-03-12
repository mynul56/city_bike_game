import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../screens/city_selection/city_selection_screen.dart';
import '../../screens/game/game_screen.dart';
import '../../screens/game_over/game_over_screen.dart';
import '../../screens/home/home_screen.dart';
import '../../screens/leaderboard/leaderboard_screen.dart';
import '../../screens/settings/settings_screen.dart';
import '../../screens/splash/splash_screen.dart';

class AppRouter {
  AppRouter._();

  static const String splash = '/';
  static const String home = '/home';
  static const String citySelection = '/city-selection';
  static const String game = '/game';
  static const String gameOver = '/game-over';
  static const String leaderboard = '/leaderboard';
  static const String settings = '/settings';

  static final GoRouter router = GoRouter(
    initialLocation: splash,
    debugLogDiagnostics: false,
    routes: [
      GoRoute(
        path: splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: home,
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: citySelection,
        builder: (context, state) => const CitySelectionScreen(),
      ),
      GoRoute(
        path: game,
        builder: (context, state) {
          final city = (state.extra as Map<String, dynamic>?)?['city'] as String? ?? 'tokyo';
          return GameScreen(city: city);
        },
      ),
      GoRoute(
        path: gameOver,
        builder: (context, state) {
          final data = state.extra as Map<String, dynamic>? ?? {};
          return GameOverScreen(
            score: data['score'] as int? ?? 0,
            coins: data['coins'] as int? ?? 0,
            distance: (data['distance'] as num?)?.toDouble() ?? 0,
            city: data['city'] as String? ?? 'tokyo',
          );
        },
      ),
      GoRoute(
        path: leaderboard,
        builder: (context, state) => const LeaderboardScreen(),
      ),
      GoRoute(
        path: settings,
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      body: Center(
        child: Text(
          'Page not found',
          style: const TextStyle(color: Colors.white),
        ),
      ),
    ),
  );
}
