import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logger/logger.dart';

import '../../core/constants/game_constants.dart';
import '../../repositories/game_repository.dart';
import '../../services/storage_service.dart';
import 'game_event.dart';
import 'game_state.dart';

class GameBloc extends Bloc<GameEvent, GameState> {
  final GameRepository _gameRepository;
  final StorageService _storage;
  final Logger _log = Logger();

  String? _currentSessionId;

  GameBloc(this._gameRepository, this._storage)
      : super(const GameState.initial().copyWith(
          highScore: 0, // loaded async below
          speed: GameConstants.initialSpeed,
        )) {
    on<StartGameEvent>(_onStartGame);
    on<PauseGameEvent>(_onPauseGame);
    on<ResumeGameEvent>(_onResumeGame);
    on<GameOverEvent>(_onGameOver);
    on<UpdateScoreEvent>(_onUpdateScore);
    on<CollectCoinEvent>(_onCollectCoin);
    on<NearMissEvent>(_onNearMiss);
    on<HideNearMissPopupEvent>(_onHideNearMissPopup);
    on<RestartGameEvent>(_onRestartGame);
  }

  Future<void> _onStartGame(
    StartGameEvent event,
    Emitter<GameState> emit,
  ) async {
    final highScore = _storage.highScore;
    emit(GameState(
      status: GameStatus.playing,
      city: event.city,
      highScore: highScore,
      speed: GameConstants.initialSpeed,
      nitroLevel: GameConstants.nitroMax,
      gear: 1,
    ));

    try {
      final session = await _gameRepository.startSession(event.city);
      _currentSessionId = session['sessionId'] as String?;
    } catch (e) {
      _log.w('Could not start remote session: $e');
    }
  }

  void _onPauseGame(PauseGameEvent event, Emitter<GameState> emit) {
    if (state.status == GameStatus.playing) {
      emit(state.copyWith(status: GameStatus.paused));
    }
  }

  void _onResumeGame(ResumeGameEvent event, Emitter<GameState> emit) {
    if (state.status == GameStatus.paused) {
      emit(state.copyWith(status: GameStatus.playing));
    }
  }

  Future<void> _onGameOver(
    GameOverEvent event,
    Emitter<GameState> emit,
  ) async {
    emit(state.copyWith(
      status: GameStatus.over,
      score: event.score,
      coins: event.coins,
      distance: event.distance,
    ));

    // Persist high score locally
    if (event.score > _storage.highScore) {
      await _storage.saveHighScore(event.score);
    }

    final totalCoins = _storage.totalCoins + event.coins;
    await _storage.saveTotalCoins(totalCoins);

    // Submit session to backend
    try {
      if (_currentSessionId != null) {
        await _gameRepository.finishSession(
          sessionId: _currentSessionId!,
          score: event.score,
          coins: event.coins,
          distance: event.distance,
          topSpeed: state.speed,
          durationSeconds: (event.distance / (state.speed / 100)).round(),
        );
      }
    } catch (e) {
      _log.w('Could not finish remote session: $e');
    }
  }

  void _onUpdateScore(UpdateScoreEvent event, Emitter<GameState> emit) {
    emit(state.copyWith(
      score: event.score,
      coins: event.coins,
      distance: event.distance,
      speed: event.speed,
      nitroLevel: event.nitroLevel,
      gear: event.gear,
    ));
  }

  Future<void> _onNearMiss(NearMissEvent event, Emitter<GameState> emit) async {
    emit(state.copyWith(
      score: state.score + event.bonusPoints,
      nearMissStreak: event.streak,
      showNearMissPopup: true,
      nearMissBonusPoints: event.bonusPoints,
    ));
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (!emit.isDone) {
      emit(state.copyWith(showNearMissPopup: false));
    }
  }

  void _onHideNearMissPopup(HideNearMissPopupEvent event, Emitter<GameState> emit) {
    emit(state.copyWith(showNearMissPopup: false));
  }

  void _onCollectCoin(CollectCoinEvent event, Emitter<GameState> emit) {
    emit(state.copyWith(coins: event.totalCoins));
  }

  void _onRestartGame(RestartGameEvent event, Emitter<GameState> emit) {
    emit(const GameState.initial().copyWith(
      city: state.city,
      highScore: _storage.highScore,
      nitroLevel: GameConstants.nitroMax,
      gear: 1,
    ));
  }
}
