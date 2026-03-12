import 'dart:math';

import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../../core/constants/game_constants.dart';

/// Parallax-style background that scrolls slowly behind the road.
class BackgroundComponent extends PositionComponent {
  final String city;
  final Random _rng = Random(42); // Fixed seed for deterministic placement

  // Building data
  late final List<_Building> _buildings;
  double _scrollY = 0;

  BackgroundComponent({required this.city});

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _buildings = _generateBuildings();
  }

  List<_Building> _generateBuildings() {
    final buildings = <_Building>[];
    // Left side buildings
    for (var i = 0; i < 12; i++) {
      buildings.add(_Building(
        x: _rng.nextDouble() * 60,
        y: i * 90.0 - 200,
        width: 40 + _rng.nextInt(30).toDouble(),
        height: 80 + _rng.nextInt(120).toDouble(),
        color: _randomBuildingColor(),
        hasNeon: city == GameConstants.cityTokyo && _rng.nextBool(),
        side: BuildingSide.left,
      ));
    }
    // Right side buildings
    for (var i = 0; i < 12; i++) {
      buildings.add(_Building(
        x: 0,
        y: i * 90.0 - 200,
        width: 40 + _rng.nextInt(30).toDouble(),
        height: 80 + _rng.nextInt(120).toDouble(),
        color: _randomBuildingColor(),
        hasNeon: city == GameConstants.cityTokyo && _rng.nextBool(),
        side: BuildingSide.right,
      ));
    }
    return buildings;
  }

  Color _randomBuildingColor() {
    if (city == GameConstants.cityTokyo) {
      const colors = [
        Color(0xFF1A1A2E),
        Color(0xFF16213E),
        Color(0xFF0F3460),
        Color(0xFF1C1C3C),
      ];
      return colors[_rng.nextInt(colors.length)];
    } else {
      const colors = [
        Color(0xFF3E2723),
        Color(0xFF4E342E),
        Color(0xFF5D4037),
        Color(0xFF795548),
      ];
      return colors[_rng.nextInt(colors.length)];
    }
  }

  @override
  void render(Canvas canvas) {
    final size = this.size;

    // Sky gradient
    final skyRect = Rect.fromLTWH(0, 0, size.x, size.y);
    final skyGradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: city == GameConstants.cityTokyo
          ? const [Color(0xFF050510), Color(0xFF0D0D21), Color(0xFF1A0A2E)]
          : const [Color(0xFFFF8C42), Color(0xFFFF6B35), Color(0xFF3E2723)],
    );
    canvas.drawRect(skyRect, Paint()..shader = skyGradient.createShader(skyRect));

    // Stars (Tokyo only)
    if (city == GameConstants.cityTokyo) {
      _drawStars(canvas, size);
    }

    // Desert haze (Dubai)
    if (city == GameConstants.cityDubai) {
      _drawDesertHaze(canvas, size);
    }

    // Buildings
    final roadLeft = (size.x - GameConstants.roadWidth) / 2;
    for (final b in _buildings) {
      b.render(canvas, roadLeft, size.x, _scrollY);
    }
  }

  void _drawStars(Canvas canvas, Vector2 size) {
    final starPaint = Paint()..color = const Color(0xCCFFFFFF);
    final rng = Random(0);
    for (var i = 0; i < 80; i++) {
      final sx = rng.nextDouble() * size.x;
      final sy = rng.nextDouble() * size.y * 0.6;
      canvas.drawCircle(Offset(sx, sy), rng.nextDouble() * 1.5 + 0.5, starPaint);
    }
  }

  void _drawDesertHaze(Canvas canvas, Vector2 size) {
    final hazePaint = Paint()
      ..color = const Color(0x22FFC400)
      ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 40);
    canvas.drawOval(
        Rect.fromCenter(center: Offset(size.x / 2, size.y * 0.4), width: size.x * 1.5, height: size.y * 0.4), hazePaint);
  }

  @override
  void update(double dt) {
    super.update(dt);
    // Background scrolls at ~20% of road speed for parallax
    _scrollY += 40 * dt;
    if (_scrollY > 90) _scrollY -= 90;
  }
}

enum BuildingSide { left, right }

class _Building {
  final double x;
  final double y;
  final double width;
  final double height;
  final Color color;
  final bool hasNeon;
  final BuildingSide side;

  _Building({
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    required this.color,
    required this.hasNeon,
    required this.side,
  });

  void render(Canvas canvas, double roadLeft, double screenWidth, double scrollY) {
    final actualY = (y + scrollY) % (12 * 90.0) - 200;
    double actualX;
    if (side == BuildingSide.left) {
      actualX = x;
    } else {
      actualX = screenWidth - x - width;
    }

    final rect = Rect.fromLTWH(actualX, actualY, width, height);

    // Body
    canvas.drawRect(rect, Paint()..color = color);

    // Windows
    final windowPaint = Paint()
      ..color = hasNeon ? const Color(0xFF00E5FF).withOpacity(0.7) : const Color(0xFFFFFFCC).withOpacity(0.5);
    for (var row = 0; row < (height / 18).floor(); row++) {
      for (var col = 0; col < (width / 14).floor(); col++) {
        if ((row + col) % 3 != 0) {
          canvas.drawRect(
            Rect.fromLTWH(actualX + 4 + col * 14, actualY + 6 + row * 18, 8, 10),
            windowPaint,
          );
        }
      }
    }

    // Neon sign (Tokyo)
    if (hasNeon) {
      final neonPaint = Paint()
        ..color = const Color(0xFFFF00FF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 6);
      canvas.drawRect(Rect.fromLTWH(actualX + 4, actualY + 8, width - 8, 16), neonPaint);
    }
  }
}
