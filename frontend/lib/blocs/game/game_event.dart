import 'package:equatable/equatable.dart';

abstract class GameEvent extends Equatable {
  const GameEvent();
  @override
  List<Object?> get props => [];
}

class StartGameEvent extends GameEvent {
  final String city;
  const StartGameEvent(this.city);
  @override
  List<Object?> get props => [city];
}

class PauseGameEvent extends GameEvent {
  const PauseGameEvent();
}

class ResumeGameEvent extends GameEvent {
  const ResumeGameEvent();
}

class GameOverEvent extends GameEvent {
  final int score;
  final int coins;
  final double distance;
  const GameOverEvent({
    required this.score,
    required this.coins,
    required this.distance,
  });
  @override
  List<Object?> get props => [score, coins, distance];
}

class UpdateScoreEvent extends GameEvent {
  final int score;
  final int coins;
  final double distance;
  final double speed;
  const UpdateScoreEvent({
    required this.score,
    required this.coins,
    required this.distance,
    required this.speed,
  });
  @override
  List<Object?> get props => [score, coins, distance, speed];
}

class CollectCoinEvent extends GameEvent {
  final int totalCoins;
  const CollectCoinEvent(this.totalCoins);
  @override
  List<Object?> get props => [totalCoins];
}

class RestartGameEvent extends GameEvent {
  const RestartGameEvent();
}
