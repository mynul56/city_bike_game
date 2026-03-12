import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import 'blocs/auth/auth_bloc.dart';
import 'blocs/game/game_bloc.dart';
import 'blocs/leaderboard/leaderboard_bloc.dart';
import 'blocs/settings/settings_bloc.dart';
import 'blocs/settings/settings_event.dart';
import 'core/di/injection.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to portrait
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Transparent status bar
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));

  // Dependency injection
  await setupInjection();

  runApp(const CityBikeRaceApp());
}

class CityBikeRaceApp extends StatelessWidget {
  const CityBikeRaceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (_) => GetIt.instance<AuthBloc>(),
        ),
        BlocProvider<GameBloc>(
          create: (_) => GetIt.instance<GameBloc>(),
        ),
        BlocProvider<LeaderboardBloc>(
          create: (_) => GetIt.instance<LeaderboardBloc>(),
        ),
        BlocProvider<SettingsBloc>(
          create: (_) => GetIt.instance<SettingsBloc>()..add(const LoadSettingsEvent()),
        ),
      ],
      child: MaterialApp.router(
        title: 'City Bike Race',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        routerConfig: AppRouter.router,
      ),
    );
  }
}
