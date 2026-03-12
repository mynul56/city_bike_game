import 'package:equatable/equatable.dart';

enum GameStatus { idle, playing, paused, over }

class GameState extends Equatable {
  final GameStatus status;
  final String city;
  final int score;
  final int coins;
  final double distance;
  final double speed;
  final int highScore;
  final bool isBoosting;
  final double nitroLevel;
  final int gear;
  final int nearMissStreak;
  final bool showNearMissPopup;
  final int nearMissBonusPoints;

  const GameState({
    this.status = GameStatus.idle,
    this.city = 'tokyo',
    this.score = 0,
    this.coins = 0,
    this.distance = 0,
    this.speed = 280,
    this.highScore = 0,
    this.isBoosting = false,
    this.nitroLevel = 100.0,
    this.gear = 1,
    this.nearMissStreak = 0,
    this.showNearMissPopup = false,
    this.nearMissBonusPoints = 0,
  });

  const GameState.initial() : this();

  bool get isPlaying => status == GameStatus.playing;
  bool get isPaused => status == GameStatus.paused;
  bool get isGameOver => status == GameStatus.over;
  bool get isNewHighScore => score > highScore;

  GameState copyWith({
    GameStatus? status,
    String? city,
    int? score,
    int? coins,
    double? distance,
    double? speed,
    int? highScore,
    bool? isBoosting,
    double? nitroLevel,
    int? gear,
    int? nearMissStreak,
    bool? showNearMissPopup,
    int? nearMissBonusPoints,
  }) =>
      GameState(
        status: status ?? this.status,
        city: city ?? this.city,
        score: score ?? this.score,
        coins: coins ?? this.coins,
        distance: distance ?? this.distance,
        speed: speed ?? this.speed,
        highScore: highScore ?? this.highScore,
        isBoosting: isBoosting ?? this.isBoosting,
        nitroLevel: nitroLevel ?? this.nitroLevel,
        gear: gear ?? this.gear,
        nearMissStreak: nearMissStreak ?? this.nearMissStreak,
        showNearMissPopup: showNearMissPopup ?? this.showNearMissPopup,
        nearMissBonusPoints: nearMissBonusPoints ?? this.nearMissBonusPoints,
      );

  /// Formatted distance string e.g. "1.23 km"
  String get distanceFormatted =>
      distance >= 1000 ? '${(distance / 1000).toStringAsFixed(2)} km' : '${distance.toStringAsFixed(0)} m';

  /// Speed in km/h string
  String get speedFormatted => '${(speed * 0.036).toStringAsFixed(0)} km/h';

  @override
  List<Object?> get props => [
        status,
        city,
        score,
        coins,
        distance,
        speed,
        highScore,
        isBoosting,
        nitroLevel,
        gear,
        nearMissStreak,
        showNearMissPopup,
        nearMissBonusPoints,
      ];
}
