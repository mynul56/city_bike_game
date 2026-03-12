import 'dart:math';

import 'package:flame/components.dart';
import 'package:flame/game.dart';

import '../core/constants/game_constants.dart';
import 'components/background_component.dart';
import 'components/coin_component.dart';
import 'components/player_bike.dart';
import 'components/road_component.dart';
import 'components/traffic_vehicle.dart';

/// Callbacks fired by the game engine to update the outside world (BLoC, UI).
typedef OnScoreUpdate = void Function(int score, int coins, double distance, double speed);
typedef OnGameOver = void Function(int score, int coins, double distance);
typedef OnCoinCollected = void Function(int totalCoins);

class CityBikeGame extends FlameGame with HasCollisionDetection {
  final String city;
  final OnScoreUpdate? onScoreUpdate;
  final OnGameOver? onGameOver;
  final OnCoinCollected? onCoinCollected;

  CityBikeGame({
    required this.city,
    this.onScoreUpdate,
    this.onGameOver,
    this.onCoinCollected,
  });

  // ── State ─────────────────────────────────────────────────────────────────
  late PlayerBike _player;
  late RoadComponent _road;
  late BackgroundComponent _bg;

  bool _running = false;
  double _speed = GameConstants.initialSpeed;
  int _score = 0;
  int _coins = 0;
  double _distance = 0;

  double _tSpeedIncrease = 0;
  double _tTrafficSpawn = 0;
  double _tCoinSpawn = 0;
  double _tScore = 0;

  final Random _rng = Random();

  // ── Getters ───────────────────────────────────────────────────────────────
  double get gameSpeed => _speed;
  int get score => _score;
  int get coins => _coins;
  double get distance => _distance;

  // ── Lifecycle ─────────────────────────────────────────────────────────────
  @override
  Future<void> onLoad() async {
    await super.onLoad();
    camera.viewfinder.anchor = Anchor.topLeft;
    _setupScene();
    _running = true;
  }

  void _setupScene() {
    _bg = BackgroundComponent(city: city)..size = size;
    add(_bg);

    _road = RoadComponent();
    add(_road);

    final laneX = _laneX(1);
    _player = PlayerBike(
      startX: laneX,
      startY: size.y * 0.75,
      onCrash: _handleCollision,
    );
    add(_player);
  }

  // ── Game loop ─────────────────────────────────────────────────────────────
  @override
  void update(double dt) {
    super.update(dt);
    if (!_running) return;

    _road.scroll(_speed, dt);
    _distance += _speed * dt / 100;

    // Score ticker
    _tScore += dt;
    if (_tScore >= 0.5) {
      _score += GameConstants.scoreInterval;
      _tScore = 0;
      onScoreUpdate?.call(_score, _coins, _distance, _speed);
    }

    // Speed ramp
    _tSpeedIncrease += dt;
    if (_tSpeedIncrease >= GameConstants.speedIncreaseInterval) {
      _speed = (_speed + GameConstants.speedIncrement).clamp(GameConstants.initialSpeed, GameConstants.maxSpeed);
      _tSpeedIncrease = 0;
    }

    // Traffic spawn
    _tTrafficSpawn += dt;
    final spawnInterval = (GameConstants.trafficSpawnInterval * GameConstants.initialSpeed / _speed)
        .clamp(GameConstants.minTrafficSpawnInterval, GameConstants.trafficSpawnInterval);
    if (_tTrafficSpawn >= spawnInterval) {
      _spawnTraffic();
      _tTrafficSpawn = 0;
    }

    // Coin spawn
    _tCoinSpawn += dt;
    if (_tCoinSpawn >= GameConstants.coinSpawnInterval) {
      _spawnCoins();
      _tCoinSpawn = 0;
    }
  }

  // ── Spawning ──────────────────────────────────────────────────────────────
  void _spawnTraffic() {
    final lane = _rng.nextInt(GameConstants.laneCount);
    final type = VehicleType.values[_rng.nextInt(VehicleType.values.length)];
    add(TrafficVehicle(
      lane: lane,
      laneX: _laneX(lane),
      speed: _speed * 0.55,
      type: type,
    ));
  }

  void _spawnCoins() {
    final lane = _rng.nextInt(GameConstants.laneCount);
    final count = _rng.nextInt(3) + 1;
    for (var i = 0; i < count; i++) {
      add(CoinComponent(
        laneX: _laneX(lane),
        startY: -GameConstants.coinSize - i * 44.0,
        speed: _speed,
        onCollected: _onCoinCollected,
      ));
    }
  }

  void _onCoinCollected() {
    _coins += GameConstants.coinValue;
    _score += GameConstants.coinValue;
    onCoinCollected?.call(_coins);
    onScoreUpdate?.call(_score, _coins, _distance, _speed);
  }

  void _handleCollision() {
    if (!_running) return;
    _running = false;
    onGameOver?.call(_score, _coins, _distance);
  }

  // ── Controls (called by GameScreen GestureDetector) ───────────────────────
  void swipeLeft() {
    if (_running) _player.moveLeft();
  }

  void swipeRight() {
    if (_running) _player.moveRight();
  }

  void swipeUp() {
    if (_running) _player.activateBoost();
  }

  void swipeDown() {
    // brake — just slow down briefly (could add dedicated brake logic)
  }

  void pauseGame() {
    if (_running) {
      _running = false;
      pauseEngine();
    }
  }

  void resumeGame() {
    if (!_running) {
      _running = true;
      resumeEngine();
    }
  }

  void resetGame() {
    _running = false;
    removeAll(children.where((c) => c is! BackgroundComponent).toList());

    _speed = GameConstants.initialSpeed;
    _score = 0;
    _coins = 0;
    _distance = 0;
    _tSpeedIncrease = 0;
    _tTrafficSpawn = 0;
    _tCoinSpawn = 0;
    _tScore = 0;

    _road = RoadComponent();
    add(_road);

    _player = PlayerBike(
      startX: _laneX(1),
      startY: size.y * 0.75,
      onCrash: _handleCollision,
    );
    add(_player);

    _running = true;
    if (paused) resumeEngine();
  }

  // ── Helpers ───────────────────────────────────────────────────────────────
  double _laneX(int index) {
    final roadLeft = (size.x - GameConstants.roadWidth) / 2;
    final laneWidth = GameConstants.roadWidth / GameConstants.laneCount;
    return roadLeft + laneWidth * index + laneWidth / 2;
  }
}
