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

  // Nitro
  bool _nitroActive = false;
  double _nitroFlameTime = 0;

  // Lean during lane change (up to ~22°)
  double _leanAngle = 0;

  // Wobble
  double _wobbleTime = 0;

  // Near-miss yellow flash (0 → 1 intensity, fades out)
  double _nearMissFlash = 0;

  static const double _transitionDuration = GameConstants.laneTransitionDuration;
  static const double _maxLean = 0.38; // radians ≈ 22°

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

  // ── Public API ─────────────────────────────────────────────────────────────
  void setNitroActive(bool active) => _nitroActive = active;

  void triggerNearMissFlash() => _nearMissFlash = 1.0;

  // ── Rendering ─────────────────────────────────────────────────────────────
  @override
  void render(Canvas canvas) {
    _drawNitroExhaust(canvas);
    _drawBikeBody(canvas);
    if (_nearMissFlash > 0) _drawNearMissGlow(canvas);
  }

  void _drawNitroExhaust(Canvas canvas) {
    final w = size.x;
    final h = size.y;
    if (_nitroActive) {
      // Animated nitro flame — elongated teardrop below bike
      final flameLen = h * 0.5 + sin(_nitroFlameTime * 18) * h * 0.1;
      final outerPaint = Paint()
        ..shader = const LinearGradient(
          colors: [
            Color(0x00FF6600),
            Color(0xAAFF8800),
            Color(0xEEFFDD00),
          ],
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
        ).createShader(Rect.fromLTWH(w * 0.15, h, w * 0.7, flameLen))
        ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 9);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(w * 0.5, h + flameLen * 0.38), width: w * 0.52, height: flameLen),
        outerPaint,
      );
      // Inner white-hot core
      final innerPaint = Paint()
        ..color = const Color(0xBBFFFFFF)
        ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 5);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(w * 0.5, h + flameLen * 0.15), width: w * 0.22, height: flameLen * 0.38),
        innerPaint,
      );
    } else {
      // Normal exhaust haze at speed
      final speedRatio = gameRef.gameSpeed / GameConstants.maxSpeed;
      if (speedRatio > 0.25) {
        final hazePaint = Paint()
          ..color = Color.fromRGBO(180, 180, 210, (speedRatio * 0.35).clamp(0, 0.35))
          ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 8);
        canvas.drawCircle(Offset(w * 0.5, h * 1.06), 7, hazePaint);
      }
    }
  }

  void _drawBikeBody(Canvas canvas) {
    final w = size.x;
    final h = size.y;

    final bikeColor = _nitroActive ? const Color(0xFFFF8C00) : const Color(0xFFE53935);
    final accentColor = _nitroActive ? const Color(0xFFFFDD00) : const Color(0xFFFFF176);

    final bodyPaint = Paint()..color = bikeColor;

    // ── Lower fairing
    final lowerPath = Path()
      ..moveTo(w * 0.12, h * 0.54)
      ..lineTo(w * 0.04, h * 0.90)
      ..lineTo(w * 0.96, h * 0.90)
      ..lineTo(w * 0.88, h * 0.54)
      ..close();
    canvas.drawPath(lowerPath, bodyPaint);

    // ── Upper fairing (sport-bike nose)
    final upperPath = Path()
      ..moveTo(w * 0.22, h * 0.07)
      ..lineTo(w * 0.06, h * 0.27)
      ..lineTo(w * 0.12, h * 0.54)
      ..lineTo(w * 0.88, h * 0.54)
      ..lineTo(w * 0.94, h * 0.27)
      ..lineTo(w * 0.78, h * 0.07)
      ..close();
    canvas.drawPath(upperPath, bodyPaint);

    // ── Headlight / visor
    final visorPaint = Paint()..color = _nitroActive ? const Color(0xAA00EFFF) : const Color(0x8880DEEA);
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTWH(w * 0.26, h * 0.055, w * 0.48, h * 0.17),
        topLeft: const Radius.circular(7),
        topRight: const Radius.circular(7),
        bottomLeft: const Radius.circular(2),
        bottomRight: const Radius.circular(2),
      ),
      visorPaint,
    );
    // visor glare
    final glarePaint = Paint()
      ..color = Colors.white.withOpacity(0.4)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(w * 0.31, h * 0.08), Offset(w * 0.33, h * 0.21), glarePaint);

    // ── Headlight glow
    final headPaint = Paint()
      ..color = _nitroActive ? const Color(0xFFFFFF88) : const Color(0xFFFFEE55)
      ..maskFilter = MaskFilter.blur(BlurStyle.outer, _nitroActive ? 14 : 9);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.5, h * 0.038), width: w * 0.36, height: h * 0.065),
      headPaint,
    );

    // ── Racing stripe
    final stripePaint = Paint()..color = accentColor;
    canvas.drawRect(Rect.fromLTWH(w * 0.44, h * 0.27, w * 0.12, h * 0.26), stripePaint);

    // ── Rider silhouette (helmet + crouched body)
    final riderPaint = Paint()..color = const Color(0xFF1A1A1A);
    // Helmet
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.5, h * 0.175), width: w * 0.50, height: h * 0.19),
      riderPaint,
    );
    // Visor band on helmet
    canvas.drawRect(
      Rect.fromLTWH(w * 0.28, h * 0.15, w * 0.44, h * 0.04),
      Paint()..color = const Color(0xFF333333),
    );
    // Crouched body
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.17, h * 0.255, w * 0.66, h * 0.27),
        const Radius.circular(4),
      ),
      riderPaint,
    );

    // ── Wheels with rims
    final wheelPaint = Paint()..color = const Color(0xFF1A1A1A);
    final rimPaint = Paint()
      ..color = const Color(0xFF757575)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    // Front
    canvas.drawCircle(Offset(w * 0.5, h * 0.095), 9, wheelPaint);
    canvas.drawCircle(Offset(w * 0.5, h * 0.095), 5.5, rimPaint);
    // Rear
    canvas.drawCircle(Offset(w * 0.5, h * 0.905), 11, wheelPaint);
    canvas.drawCircle(Offset(w * 0.5, h * 0.905), 7, rimPaint);

    // ── Tail lights
    final tailPaint = Paint()
      ..color = const Color(0xFFFF1744)
      ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 5);
    canvas.drawRect(Rect.fromLTWH(w * 0.08, h * 0.85, w * 0.22, h * 0.055), tailPaint);
    canvas.drawRect(Rect.fromLTWH(w * 0.70, h * 0.85, w * 0.22, h * 0.055), tailPaint);
  }

  void _drawNearMissGlow(Canvas canvas) {
    final glowPaint = Paint()
      ..color = Color.fromRGBO(255, 230, 0, _nearMissFlash * 0.85)
      ..maskFilter = MaskFilter.blur(BlurStyle.outer, 22 * _nearMissFlash);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-5, -5, size.x + 10, size.y + 10),
        const Radius.circular(8),
      ),
      glowPaint,
    );
  }

  // ── Update ────────────────────────────────────────────────────────────────
  @override
  void update(double dt) {
    super.update(dt);

    // Smooth lane transition with lean
    if (_isTransitioning) {
      _transitionProgress = (_transitionProgress + dt / _transitionDuration).clamp(0.0, 1.0);
      final t = _easeInOut(_transitionProgress);
      position.x = _startX + (_targetX - _startX) * t;
      // Lean peaks mid-transition
      final direction = (_targetX - _startX).sign;
      _leanAngle = direction * _maxLean * sin(_transitionProgress * pi);
      if (_transitionProgress >= 1.0) {
        position.x = _targetX;
        _isTransitioning = false;
        _leanAngle = 0;
      }
    } else {
      _leanAngle *= 0.82; // spring back to upright
    }

    if (_nitroActive) _nitroFlameTime += dt;

    if (_nearMissFlash > 0) _nearMissFlash = (_nearMissFlash - dt * 3.5).clamp(0, 1);

    // Subtle wobble — less at higher speeds (more stable)
    _wobbleTime += dt;
    final speedRatio = gameRef.gameSpeed / GameConstants.maxSpeed;
    final wobbleAmp = (0.012 * (1.0 - speedRatio * 0.6)).clamp(0.003, 0.012);
    angle = _leanAngle + sin(_wobbleTime * 5) * wobbleAmp;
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

  // Legacy — kept for API compatibility
  void activateBoost() {}

  // ── Collision ─────────────────────────────────────────────────────────────
  @override
  void onCollisionStart(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is TrafficVehicle) onCrash();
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
    const laneWidth = GameConstants.roadWidth / GameConstants.laneCount;
    return roadLeft + laneWidth * index + laneWidth / 2;
  }

  double _easeInOut(double t) => t < 0.5 ? 2 * t * t : -1 + (4 - 2 * t) * t;
}

