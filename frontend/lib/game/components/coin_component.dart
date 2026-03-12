import 'dart:math';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../../core/constants/game_constants.dart';
import '../city_bike_game.dart';

class CoinComponent extends PositionComponent with CollisionCallbacks, HasGameRef<CityBikeGame> {
  final double speed;
  final VoidCallback onCollected;

  bool _collected = false;
  double _animTime = 0;

  CoinComponent({
    required double laneX,
    required double startY,
    required this.speed,
    required this.onCollected,
  }) : super(
          size: Vector2.all(GameConstants.coinSize),
          anchor: Anchor.center,
          position: Vector2(laneX, startY),
        );

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    add(CircleHitbox(isSolid: false));
  }

  @override
  void render(Canvas canvas) {
    if (_collected) return;

    // Outer glow
    final glowPaint = Paint()
      ..color = const Color(0x66FFC400)
      ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 8);
    canvas.drawCircle(Offset(size.x / 2, size.y / 2), size.x / 2 + 2, glowPaint);

    // Coin body
    final coinPaint = Paint()
      ..shader = RadialGradient(colors: [
        const Color(0xFFFFE57F),
        const Color(0xFFFFC400),
        const Color(0xFFFF8F00),
      ]).createShader(Rect.fromCircle(center: Offset(size.x / 2, size.y / 2), radius: size.x / 2));
    canvas.drawCircle(Offset(size.x / 2, size.y / 2), size.x / 2, coinPaint);

    // C letter highlight
    final textPainter = TextPainter(
      text: const TextSpan(
        text: '₿',
        style: TextStyle(
          color: Color(0xFFFF8F00),
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(
        canvas,
        Offset(
          size.x / 2 - textPainter.width / 2,
          size.y / 2 - textPainter.height / 2,
        ));
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (_collected) return;

    _animTime += dt;
    // Float up-down
    position.y += speed * dt + sin(_animTime * 3) * 0.4;

    // Remove when off-screen
    if (position.y > gameRef.size.y + size.y + 20) {
      removeFromParent();
    }
  }

  @override
  void onCollisionStart(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollisionStart(intersectionPoints, other);
    if (!_collected) {
      _collected = true;
      onCollected();
      removeFromParent();
    }
  }
}
