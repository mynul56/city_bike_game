import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../blocs/game/game_bloc.dart';
import '../../blocs/game/game_event.dart';
import '../../blocs/game/game_state.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/router/app_router.dart';
import '../../game/city_bike_game.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/hud/game_hud.dart';

class GameScreen extends StatefulWidget {
  final String city;
  const GameScreen({super.key, required this.city});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late CityBikeGame _game;
  Offset? _swipeStart;

  static const double _swipeThreshold = 40.0;

  @override
  void initState() {
    super.initState();
    final gameBloc = context.read<GameBloc>();

    _game = CityBikeGame(
      city: widget.city,
      onScoreUpdate: (score, coins, distance, speed) {
        gameBloc.add(UpdateScoreEvent(
          score: score,
          coins: coins,
          distance: distance,
          speed: speed,
        ));
      },
      onGameOver: (score, coins, distance) {
        gameBloc.add(GameOverEvent(
          score: score,
          coins: coins,
          distance: distance,
        ));
      },
      onCoinCollected: (totalCoins) {
        gameBloc.add(CollectCoinEvent(totalCoins));
      },
    );

    gameBloc.add(StartGameEvent(widget.city));
  }

  @override
  void dispose() {
    _game.pauseEngine();
    super.dispose();
  }

  void _handleSwipe(Offset delta) {
    if (delta.dx.abs() > delta.dy.abs()) {
      if (delta.dx > _swipeThreshold) {
        _game.swipeRight();
      } else if (delta.dx < -_swipeThreshold) {
        _game.swipeLeft();
      }
    } else {
      if (delta.dy < -_swipeThreshold) {
        _game.swipeUp();
      } else if (delta.dy > _swipeThreshold) {
        _game.swipeDown();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<GameBloc, GameState>(
      listenWhen: (prev, curr) => prev.status != curr.status && curr.status == GameStatus.over,
      listener: (context, state) {
        context.pushReplacement(
          AppRouter.gameOver,
          extra: {
            'score': state.score,
            'coins': state.coins,
            'distance': state.distance,
            'city': state.city,
          },
        );
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          fit: StackFit.expand,
          children: [
            // Game canvas with swipe gesture wrapper
            GestureDetector(
              onPanStart: (d) => _swipeStart = d.globalPosition,
              onPanEnd: (d) {
                if (_swipeStart == null) return;
                final delta = d.globalPosition - _swipeStart!;
                _handleSwipe(delta);
                _swipeStart = null;
              },
              child: GameWidget(game: _game),
            ),

            // HUD overlay
            BlocBuilder<GameBloc, GameState>(
              buildWhen: (prev, curr) => prev.score != curr.score || prev.coins != curr.coins || prev.speed != curr.speed,
              builder: (context, state) => GameHud(
                score: state.score,
                coins: state.coins,
                speedFormatted: state.speedFormatted,
                onPause: () {
                  _game.pauseGame();
                  context.read<GameBloc>().add(const PauseGameEvent());
                  _showPauseDialog(context);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showPauseDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('PAUSED', style: AppTextStyles.headlineLarge),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PrimaryButton(
              label: 'RESUME',
              icon: Icons.play_arrow_rounded,
              onPressed: () {
                Navigator.pop(context);
                _game.resumeGame();
                context.read<GameBloc>().add(const ResumeGameEvent());
              },
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                context.go(AppRouter.home);
              },
              child: Text('QUIT TO MENU', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.error)),
            ),
          ],
        ),
      ),
    );
  }
}
