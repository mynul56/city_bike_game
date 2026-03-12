import 'dart:math';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../../core/constants/game_constants.dart';
import '../city_bike_game.dart';
import 'traffic_vehicle.dart';

class PlayerBike extends PositionComponent with CollisionCallbacks, HasGameRef<CityBikeGame> {
  final VoidCallback onCrash;

  int _laneIndex = 1;
  double _targetX = 0;
  double _startX = 0;
  bool _isTransitioning = false;
  double _transitionProgress = 0;

  // Boost state
  bool _isBoosting = false;
  double _boostTimer = 0;

  // Visual wobble
  double _wobbleAngle = 0;
  double _wobbleTime = 0;

  static const double _transitionDuration = GameConstants.laneTransitionDuration;

  PlayerBike({
    required double startX,
    required double startY,
    required this.onCrash,
  }) : super(
          size: Vector2(GameConstants.playerWidth, GameConstants.playerHeight),
          anchor: Anchor.center,
          position: Vector2(startX, startY),
        ) {
    _targetX = startX;
    _startX = startX;
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    add(RectangleHitbox(
      size: Vector2(size.x * 0.7, size.y * 0.85),
      position: Vector2(size.x * 0.15, size.y * 0.075),
    ));
  }

  @override
  void render(Canvas canvas) {
    final bodyPaint = Paint()..color = _isBoosting ? const Color(0xFFFF6F00) : const Color(0xFFFF3D00);

    // Bike body
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.x * 0.2, size.y * 0.1, size.x * 0.6, size.y * 0.8),
        const Radius.circular(6),
      ),
      bodyPaint,
    );

    // Handlebar
    final metalPaint = Paint()..color = const Color(0xFF9E9E9E);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.x * 0.05, size.y * 0.12, size.x * 0.9, size.y * 0.08),
        const Radius.circular(4),
      ),
      metalPaint,
    );

    // Wheels
    final wheelPaint = Paint()..color = const Color(0xFF1A1A1A);
    canvas.drawCircle(Offset(size.x * 0.5, size.y * 0.13), 9, wheelPaint);
    canvas.drawCircle(Offset(size.x * 0.5, size.y * 0.87), 9, wheelPaint);

    // Headlight glow
    final headPaint = Paint()
      ..color = const Color(0xFFFFFF88)
      ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 6);
    canvas.drawCircle(Offset(size.x * 0.5, size.y * 0.06), 4, headPaint);

    // Boost trail
    if (_isBoosting) {
      final trailPaint = Paint()
        ..color = const Color(0x88FF6F00)
        ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 12);
      canvas.drawRect(
        Rect.fromLTWH(size.x * 0.1, size.y * 0.85, size.x * 0.8, size.y * 0.3),
        trailPaint,
      );
    }
  }

  @override
  void update(double dt) {
    super.update(dt);

    // Smooth lane transition
    if (_isTransitioning) {
      _transitionProgress = (_transitionProgress + dt / _transitionDuration).clamp(0.0, 1.0);
      final t = _easeInOut(_transitionProgress);
      position.x = _startX + (_targetX - _startX) * t;
      if (_transitionProgress >= 1.0) {
        position.x = _targetX;
        _isTransitioning = false;
      }
    }

    // Boost timer
    if (_isBoosting) {
      _boostTimer -= dt;
      if (_boostTimer <= 0) _isBoosting = false;
    }

    // Subtle wobble
    _wobbleTime += dt;
    _wobbleAngle = sin(_wobbleTime * 4) * 0.015;
    angle = _wobbleAngle;
  }

  // ── Public controls ───────────────────────────────────────────────────────

  void moveLeft() {
    if (_laneIndex > 0 && !_isTransitioning) {
      _laneIndex--;
      _beginTransition(_laneXFor(_laneIndex));
    }
  }

  void moveRight() {
    if (_laneIndex < GameConstants.laneCount - 1 && !_isTransitioning) {
      _laneIndex++;
      _beginTransition(_laneXFor(_laneIndex));
    }
  }

  void activateBoost() {
    _isBoosting = true;
    _boostTimer = GameConstants.boostDuration;
  }

  // ── Collision ─────────────────────────────────────────────────────────────

  @override
  void onCollisionStart(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is TrafficVehicle) {
      onCrash();
    }
  }

  // ── Private helpers ───────────────────────────────────────────────────────

  void _beginTransition(double targetX) {
    _startX = position.x;
    _targetX = targetX;
    _transitionProgress = 0;
    _isTransitioning = true;
  }

  double _laneXFor(int index) {
    final roadLeft = (gameRef.size.x - GameConstants.roadWidth) / 2;
    final laneWidth = GameConstants.roadWidth / GameConstants.laneCount;
    return roadLeft + laneWidth * index + laneWidth / 2;
  }

  double _easeInOut(double t) => t < 0.5 ? 2 * t * t : -1 + (4 - 2 * t) * t;
}
