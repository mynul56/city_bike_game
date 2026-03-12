import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../blocs/game/game_bloc.dart';
import '../../blocs/game/game_event.dart';
import '../../blocs/game/game_state.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/constants/game_constants.dart';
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
      onScoreUpdate: (score, coins, distance, speed, nitro, gear) {
        gameBloc.add(UpdateScoreEvent(
          score: score,
          coins: coins,
          distance: distance,
          speed: speed,
          nitroLevel: nitro,
          gear: gear,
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
      onNearMiss: (bonusPoints, streak) {
        gameBloc.add(NearMissEvent(bonusPoints: bonusPoints, streak: streak));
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
    _swipeStart = null;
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
            // ── Game canvas with swipe controls ─────────────────────────
            GestureDetector(
              onPanStart: (d) => _swipeStart = d.globalPosition,
              onPanEnd: (d) {
                if (_swipeStart == null) return;
                _handleSwipe(d.globalPosition - _swipeStart!);
              },
              child: GameWidget(game: _game),
            ),

            // ── HUD overlay ──────────────────────────────────────────────
            BlocBuilder<GameBloc, GameState>(
              buildWhen: (prev, curr) =>
                  prev.score != curr.score ||
                  prev.coins != curr.coins ||
                  prev.speed != curr.speed ||
                  prev.nitroLevel != curr.nitroLevel ||
                  prev.gear != curr.gear ||
                  prev.showNearMissPopup != curr.showNearMissPopup,
              builder: (context, state) => GameHud(
                score: state.score,
                coins: state.coins,
                speedFormatted: state.speedFormatted,
                nitroLevel: state.nitroLevel,
                gear: state.gear,
                showNearMiss: state.showNearMissPopup,
                nearMissPoints: state.nearMissBonusPoints,
                nearMissStreak: state.nearMissStreak,
                onPause: () {
                  _game.pauseGame();
                  context.read<GameBloc>().add(const PauseGameEvent());
                  _showPauseDialog(context);
                },
              ),
            ),

            // ── NITRO button (bottom-right, hold to activate) ────────────
            BlocBuilder<GameBloc, GameState>(
              buildWhen: (prev, curr) => prev.nitroLevel != curr.nitroLevel,
              builder: (context, state) {
                final hasNitro = state.nitroLevel >= GameConstants.nitroMinToActivate;
                return Positioned(
                  bottom: 18,
                  right: 20,
                  child: GestureDetector(
                    onTapDown: (_) => _game.activateNitro(true),
                    onTapUp: (_) => _game.activateNitro(false),
                    onTapCancel: () => _game.activateNitro(false),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 120),
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: hasNitro
                            ? const RadialGradient(
                                colors: [Color(0xFF00E5FF), Color(0xFF006494)],
                              )
                            : const RadialGradient(
                                colors: [Color(0xFF444444), Color(0xFF222222)],
                              ),
                        border: Border.all(
                          color: hasNitro ? AppColors.accent.withOpacity(0.8) : Colors.white12,
                          width: 2,
                        ),
                        boxShadow: hasNitro
                            ? [
                                BoxShadow(
                                  color: AppColors.accent.withOpacity(0.5),
                                  blurRadius: 18,
                                  spreadRadius: 2,
                                ),
                              ]
                            : [],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.bolt_rounded,
                            color: hasNitro ? Colors.white : Colors.white30,
                            size: 28,
                          ),
                          Text(
                            'NITRO',
                            style: AppTextStyles.labelSmall.copyWith(
                              color: hasNitro ? Colors.white : Colors.white30,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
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
        title: const Text('PAUSED', style: AppTextStyles.headlineLarge),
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
