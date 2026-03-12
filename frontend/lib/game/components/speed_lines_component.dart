import 'dart:math';

import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../../core/constants/game_constants.dart';

/// Full-screen vertical speed lines that appear at high speed (NFS motion-blur effect).
class SpeedLinesComponent extends PositionComponent {
  double _speed = GameConstants.initialSpeed;
  final Random _rng = Random(7);
  late final List<_SpeedLine> _lines;

  static const int _lineCount = 30;
  // Speed threshold at which lines start appearing
  static const double _threshold = 380.0;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _lines = List.generate(_lineCount, (_) => _SpeedLine(_rng));
  }

  void updateSpeed(double speed) => _speed = speed;

  /// Intensity 0..1 — how strongly lines are drawn.
  double get _intensity => ((_speed - _threshold) / (GameConstants.maxSpeed - _threshold)).clamp(0.0, 1.0);

  @override
  void update(double dt) {
    super.update(dt);
    if (_intensity <= 0) return;
    for (final line in _lines) {
      line.update(dt, _speed, size);
    }
  }

  @override
  void render(Canvas canvas) {
    final intensity = _intensity;
    if (intensity <= 0) return;
    for (final line in _lines) {
      line.render(canvas, intensity);
    }
  }
}

class _SpeedLine {
  double x = 0;
  double y = 0;
  double length = 0;
  double fallSpeed = 0;
  double opacity = 0;

  _SpeedLine(Random rng) {
    _reset(rng, 400, 800);
  }

  void _reset(Random rng, double screenW, double screenH) {
    x = rng.nextDouble() * screenW;
    y = rng.nextDouble() * screenH;
    length = 28 + rng.nextDouble() * 90;
    fallSpeed = 900 + rng.nextDouble() * 500;
    opacity = 0.07 + rng.nextDouble() * 0.22;
  }

  void update(double dt, double gameSpeed, Vector2 screenSize) {
    y += fallSpeed * dt * (gameSpeed / GameConstants.maxSpeed);
    if (y > screenSize.y + length) {
      final rng = Random();
      x = rng.nextDouble() * screenSize.x;
      y = -length;
      length = 28 + rng.nextDouble() * 90;
      opacity = 0.06 + rng.nextDouble() * 0.20;
      fallSpeed = 900 + rng.nextDouble() * 550;
    }
  }

  void render(Canvas canvas, double intensity) {
    final paint = Paint()
      ..color = Colors.white.withOpacity((opacity * intensity).clamp(0, 1))
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(x, y), Offset(x, y + length * intensity), paint);
  }
}
