import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../blocs/auth/auth_bloc.dart';
import '../../blocs/game/game_bloc.dart';
import '../../blocs/leaderboard/leaderboard_bloc.dart';
import '../../blocs/settings/settings_bloc.dart';
import '../../repositories/auth_repository.dart';
import '../../repositories/game_repository.dart';
import '../../repositories/leaderboard_repository.dart';
import '../../services/ad_service.dart';
import '../../services/analytics_service.dart';
import '../../services/api_service.dart';
import '../../services/storage_service.dart';

final GetIt sl = GetIt.instance;

Future<void> setupInjection() async {
  // ── External ─────────────────────────────────────────────────────────────
  final prefs = await SharedPreferences.getInstance();
  sl.registerSingleton<SharedPreferences>(prefs);

  // ── Services ─────────────────────────────────────────────────────────────
  sl.registerSingleton<StorageService>(StorageService(sl()));
  sl.registerSingleton<ApiService>(ApiService(sl()));
  sl.registerSingleton<AnalyticsService>(AnalyticsService());
  sl.registerSingleton<AdService>(AdService());

  // ── Repositories ──────────────────────────────────────────────────────────
  sl.registerSingleton<AuthRepository>(AuthRepository(sl(), sl()));
  sl.registerSingleton<GameRepository>(GameRepository(sl()));
  sl.registerSingleton<LeaderboardRepository>(LeaderboardRepository(sl()));

  // ── BLoCs ─────────────────────────────────────────────────────────────────
  sl.registerFactory<AuthBloc>(() => AuthBloc(sl()));
  sl.registerFactory<GameBloc>(() => GameBloc(sl(), sl()));
  sl.registerFactory<LeaderboardBloc>(() => LeaderboardBloc(sl()));
  sl.registerFactory<SettingsBloc>(() => SettingsBloc(sl()));
}
