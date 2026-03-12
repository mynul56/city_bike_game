import 'dart:math';

import 'package:flame/components.dart';
import 'package:flame/game.dart';

import '../core/constants/game_constants.dart';
import 'components/background_component.dart';
import 'components/coin_component.dart';
import 'components/player_bike.dart';
import 'components/road_component.dart';
import 'components/speed_lines_component.dart';
import 'components/traffic_vehicle.dart';

/// Callbacks fired by the game engine to update the outside world (BLoC, UI).
typedef OnScoreUpdate = void Function(int score, int coins, double distance, double speed, double nitro, int gear);
typedef OnGameOver = void Function(int score, int coins, double distance);
typedef OnCoinCollected = void Function(int totalCoins);
typedef OnNearMiss = void Function(int bonusPoints, int streak);

class CityBikeGame extends FlameGame with HasCollisionDetection {
  final String city;
  final OnScoreUpdate? onScoreUpdate;
  final OnGameOver? onGameOver;
  final OnCoinCollected? onCoinCollected;
  final OnNearMiss? onNearMiss;

  CityBikeGame({
    required this.city,
    this.onScoreUpdate,
    this.onGameOver,
    this.onCoinCollected,
    this.onNearMiss,
  });

  // ── Scene objects ─────────────────────────────────────────────────────────
  late PlayerBike _player;
  late RoadComponent _road;
  late BackgroundComponent _bg;
  late SpeedLinesComponent _speedLines;

  // ── State ─────────────────────────────────────────────────────────────────
  bool _running = false;
  double _speed = GameConstants.initialSpeed; // base speed ramp
  double _effectiveSpeed = GameConstants.initialSpeed; // speed after modifiers

  int _score = 0;
  int _coins = 0;
  double _distance = 0;

  double _tSpeedIncrease = 0;
  double _tTrafficSpawn = 0;
  double _tCoinSpawn = 0;
  double _tScore = 0;

  // Nitro
  double _nitroLevel = GameConstants.nitroMax;
  bool _nitroActive = false;

  // Brake
  bool _isBraking = false;
  double _brakeTimer = 0;

  // Gear
  int _gear = 1;

  // Near miss
  int _nearMissStreak = 0;
  double _nearMissCooldown = 0;

  final Random _rng = Random();

  // ── Getters ───────────────────────────────────────────────────────────────
  double get gameSpeed => _effectiveSpeed;
  double get nitroLevel => _nitroLevel;
  int get gear => _gear;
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

    _speedLines = SpeedLinesComponent()..size = size;
    add(_speedLines);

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

    // ── Nitro management
    if (_nitroActive && _nitroLevel >= 1) {
      _nitroLevel = (_nitroLevel - GameConstants.nitroDrainRate * dt).clamp(0, GameConstants.nitroMax);
      if (_nitroLevel < 1) {
        _nitroActive = false;
        _player.setNitroActive(false);
      }
    } else if (!_nitroActive && _nitroLevel < GameConstants.nitroMax) {
      _nitroLevel = (_nitroLevel + GameConstants.nitroRechargeRate * dt).clamp(0, GameConstants.nitroMax);
    }

    // ── Brake timer
    if (_isBraking) {
      _brakeTimer -= dt;
      if (_brakeTimer <= 0) _isBraking = false;
    }

    // ── Effective speed (base × modifiers)
    _effectiveSpeed = _speed;
    if (_nitroActive) _effectiveSpeed *= GameConstants.boostMultiplier;
    if (_isBraking) _effectiveSpeed *= GameConstants.brakeMultiplier;

    // ── Gear
    _gear = _calculateGear(_speed);

    // ── Road scroll & distance
    _road.scroll(_effectiveSpeed, dt);
    _speedLines.updateSpeed(_effectiveSpeed);
    _distance += _effectiveSpeed * dt / 100;

    // ── Score ticker (every 0.5 s)
    _tScore += dt;
    if (_tScore >= 0.5) {
      _score += GameConstants.scoreInterval;
      _tScore = 0;
      onScoreUpdate?.call(_score, _coins, _distance, _effectiveSpeed, _nitroLevel, _gear);
    }

    // ── Speed ramp
    _tSpeedIncrease += dt;
    if (_tSpeedIncrease >= GameConstants.speedIncreaseInterval) {
      _speed = (_speed + GameConstants.speedIncrement).clamp(GameConstants.initialSpeed, GameConstants.maxSpeed);
      _tSpeedIncrease = 0;
    }

    // ── Traffic spawn (faster at higher speeds)
    _tTrafficSpawn += dt;
    final spawnInterval = (GameConstants.trafficSpawnInterval * GameConstants.initialSpeed / _speed)
        .clamp(GameConstants.minTrafficSpawnInterval, GameConstants.trafficSpawnInterval);
    if (_tTrafficSpawn >= spawnInterval) {
      _spawnTraffic();
      _tTrafficSpawn = 0;
    }

    // ── Coin spawn
    _tCoinSpawn += dt;
    if (_tCoinSpawn >= GameConstants.coinSpawnInterval) {
      _spawnCoins();
      _tCoinSpawn = 0;
    }

    // ── Near miss detection
    _nearMissCooldown -= dt;
    _checkNearMisses();
  }

  // ── Near Miss Detection ───────────────────────────────────────────────────
  void _checkNearMisses() {
    if (_nearMissCooldown > 0) return;

    final px = _player.position.x;
    final py = _player.position.y;
    // Expanded zone (near-miss ring outer boundary)
    const nearHalfW = GameConstants.playerWidth * 0.7 / 2 + GameConstants.nearMissRadius;
    const nearHalfH = GameConstants.playerHeight * 0.85 / 2 + GameConstants.nearMissRadius;
    // Tight zone (actual collision boundary, slightly larger than hitbox)
    const tightHalfW = GameConstants.playerWidth * 0.7 / 2 + 2;
    const tightHalfH = GameConstants.playerHeight * 0.85 / 2 + 2;

    for (final vehicle in children.whereType<TrafficVehicle>()) {
      final vx = vehicle.position.x;
      final vy = vehicle.position.y;
      final vHalfW = vehicle.size.x / 2;
      final vHalfH = vehicle.size.y / 2;

      final inNearZone = (px - vx).abs() < nearHalfW + vHalfW && (py - vy).abs() < nearHalfH + vHalfH;
      final inTightZone = (px - vx).abs() < tightHalfW + vHalfW && (py - vy).abs() < tightHalfH + vHalfH;

      if (inNearZone && !inTightZone) {
        _nearMissStreak++;
        _nearMissCooldown = GameConstants.nearMissCooldown;
        final bonus = GameConstants.nearMissBasePoints + (_nearMissStreak - 1) * GameConstants.nearMissComboBonus;
        _score += bonus;
        _player.triggerNearMissFlash();
        onNearMiss?.call(bonus, _nearMissStreak);
        break;
      }
    }
  }

  // ── Spawning ──────────────────────────────────────────────────────────────
  void _spawnTraffic() {
    final lane = _rng.nextInt(GameConstants.laneCount);
    final roll = _rng.nextDouble();
    final VehicleType type;
    if (roll < 0.05) {
      type = VehicleType.police;
    } else if (roll < 0.30) {
      type = VehicleType.truck;
    } else if (roll < 0.44) {
      type = VehicleType.bus;
    } else if (roll < 0.60) {
      type = VehicleType.taxi;
    } else {
      type = VehicleType.car;
    }
    add(TrafficVehicle(
      lane: lane,
      laneX: _laneX(lane),
      speed: _effectiveSpeed * 0.45,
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
        speed: _effectiveSpeed,
        onCollected: _onCoinCollected,
      ));
    }
  }

  void _onCoinCollected() {
    _coins += GameConstants.coinValue;
    _score += GameConstants.coinValue;
    onCoinCollected?.call(_coins);
    onScoreUpdate?.call(_score, _coins, _distance, _effectiveSpeed, _nitroLevel, _gear);
  }

  void _handleCollision() {
    if (!_running) return;
    _running = false;
    onGameOver?.call(_score, _coins, _distance);
  }

  // ── Controls ──────────────────────────────────────────────────────────────
  void swipeLeft() {
    if (_running) _player.moveLeft();
  }

  void swipeRight() {
    if (_running) _player.moveRight();
  }

  void swipeUp() {
    // Swipe-up triggers a brief nitro burst
    if (_running) activateNitro(true);
  }

  void swipeDown() {
    // Brake — slows down briefly
    if (_running && !_isBraking) {
      _isBraking = true;
      _brakeTimer = GameConstants.brakeDuration;
    }
  }

  /// Called by nitro button hold/release in GameScreen.
  void activateNitro(bool active) {
    if (!_running) return;
    if (active && _nitroLevel < GameConstants.nitroMinToActivate) return;
    _nitroActive = active;
    _player.setNitroActive(active);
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
    _effectiveSpeed = GameConstants.initialSpeed;
    _score = 0;
    _coins = 0;
    _distance = 0;
    _tSpeedIncrease = 0;
    _tTrafficSpawn = 0;
    _tCoinSpawn = 0;
    _tScore = 0;
    _nitroLevel = GameConstants.nitroMax;
    _nitroActive = false;
    _isBraking = false;
    _brakeTimer = 0;
    _nearMissStreak = 0;
    _nearMissCooldown = 0;
    _gear = 1;

    _road = RoadComponent();
    add(_road);

    _speedLines = SpeedLinesComponent()..size = size;
    add(_speedLines);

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
    const laneWidth = GameConstants.roadWidth / GameConstants.laneCount;
    return roadLeft + laneWidth * index + laneWidth / 2;
  }

  int _calculateGear(double speed) {
    const thresholds = GameConstants.gearThresholds;
    for (int i = thresholds.length - 1; i >= 0; i--) {
      if (speed >= thresholds[i]) return (i + 1).clamp(1, GameConstants.maxGear);
    }
    return 1;
  }
}

