import 'dart:math';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../../core/constants/game_constants.dart';
import '../city_bike_game.dart';

enum VehicleType { car, truck, bus, taxi, police }

class TrafficVehicle extends PositionComponent with CollisionCallbacks, HasGameRef<CityBikeGame> {
  final VehicleType type;
  final double speed;
  final int lane;
  final VoidCallback? onRemoved;

  static const Map<VehicleType, Color> _bodyColors = {
    VehicleType.car: Color(0xFF1565C0),
    VehicleType.truck: Color(0xFF558B2F),
    VehicleType.bus: Color(0xFFE65100),
    VehicleType.taxi: Color(0xFFF9A825),
    VehicleType.police: Color(0xFF0D1B2A),
  };

  double _lightPhase = 0;

  TrafficVehicle({
    required this.lane,
    required double laneX,
    required this.speed,
    required this.type,
    this.onRemoved,
  }) : super(
          size: _sizeFor(type),
          anchor: Anchor.center,
          position: Vector2(laneX, -_sizeFor(type).y),
        );

  static Vector2 _sizeFor(VehicleType t) {
    switch (t) {
      case VehicleType.car:
        return Vector2(GameConstants.carWidth, GameConstants.carHeight);
      case VehicleType.truck:
        return Vector2(GameConstants.truckWidth, GameConstants.truckHeight);
      case VehicleType.bus:
        return Vector2(GameConstants.busWidth, GameConstants.busHeight);
      case VehicleType.taxi:
        return Vector2(GameConstants.carWidth, GameConstants.carHeight);
      case VehicleType.police:
        return Vector2(GameConstants.carWidth, GameConstants.carHeight);
    }
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    add(RectangleHitbox(
      size: Vector2(size.x * 0.85, size.y * 0.9),
      position: Vector2(size.x * 0.075, size.y * 0.05),
    ));
  }

  @override
  void render(Canvas canvas) {
    final bodyColor = _bodyColors[type]!;
    final bodyPaint = Paint()..color = bodyColor;

    // Vehicle body
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.x * 0.1, size.y * 0.05, size.x * 0.8, size.y * 0.9),
        const Radius.circular(6),
      ),
      bodyPaint,
    );

    // Windshield
    final glassPaint = Paint()..color = const Color(0x884FC3F7);
    if (type == VehicleType.bus) {
      canvas.drawRect(Rect.fromLTWH(size.x * 0.15, size.y * 0.12, size.x * 0.7, size.y * 0.18), glassPaint);
    } else {
      canvas.drawRect(Rect.fromLTWH(size.x * 0.2, size.y * 0.08, size.x * 0.6, size.y * 0.2), glassPaint);
    }

    // Tail lights
    final tailPaint = Paint()
      ..color = const Color(0xFFFF1744)
      ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 4);
    canvas.drawRect(Rect.fromLTWH(size.x * 0.08, size.y * 0.88, size.x * 0.18, size.y * 0.06), tailPaint);
    canvas.drawRect(Rect.fromLTWH(size.x * 0.74, size.y * 0.88, size.x * 0.18, size.y * 0.06), tailPaint);

    // Wheels
    final wheelPaint = Paint()..color = const Color(0xFF212121);
    canvas.drawCircle(Offset(size.x * 0.2, size.y * 0.92), 6, wheelPaint);
    canvas.drawCircle(Offset(size.x * 0.8, size.y * 0.92), 6, wheelPaint);

    // Taxi stripe
    if (type == VehicleType.taxi) {
      final stripePaint = Paint()..color = const Color(0xFF212121);
      canvas.drawRect(Rect.fromLTWH(0, size.y * 0.45, size.x, size.y * 0.08), stripePaint);
    }

    // Police: siren light bar + alternating R/B strobe
    if (type == VehicleType.police) {
      // Light bar base
      final barPaint = Paint()..color = const Color(0xFF263238);
      canvas.drawRect(Rect.fromLTWH(size.x * 0.1, size.y * 0.03, size.x * 0.8, size.y * 0.065), barPaint);
      // Alternating strobe (red left, blue right — swapping each phase)
      final isRedLeft = sin(_lightPhase) > 0;
      final redPaint = Paint()
        ..color = isRedLeft ? const Color(0xFFFF1744) : const Color(0xFF2979FF)
        ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 6);
      final bluePaint = Paint()
        ..color = isRedLeft ? const Color(0xFF2979FF) : const Color(0xFFFF1744)
        ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 6);
      canvas.drawRect(Rect.fromLTWH(size.x * 0.12, size.y * 0.035, size.x * 0.34, size.y * 0.055), redPaint);
      canvas.drawRect(Rect.fromLTWH(size.x * 0.54, size.y * 0.035, size.x * 0.34, size.y * 0.055), bluePaint);
      // Police stripe
      final stripePaint = Paint()..color = const Color(0xCCFFFFFF);
      canvas.drawRect(Rect.fromLTWH(0, size.y * 0.44, size.x, size.y * 0.06), stripePaint);
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (type == VehicleType.police) _lightPhase += dt * 8.0; // fast strobe
    position.y += speed * dt;

    // Remove when off-screen
    if (position.y > gameRef.size.y + size.y + 20) {
      onRemoved?.call();
      removeFromParent();
    }
  }
}
