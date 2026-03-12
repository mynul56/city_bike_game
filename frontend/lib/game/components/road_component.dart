import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../../core/constants/game_constants.dart';
import '../city_bike_game.dart';

/// Infinite scrolling road made of looping tile segments.
class RoadComponent extends PositionComponent with HasGameRef<CityBikeGame> {
  static const double _tileHeight = 200.0;
  static const int _tileCount = GameConstants.roadTileCount + 2;

  late final List<_RoadTile> _tiles = [];

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _buildTiles();
  }

  void _buildTiles() {
    final roadLeft = (gameRef.size.x - GameConstants.roadWidth) / 2;

    for (var i = 0; i < _tileCount; i++) {
      final tile = _RoadTile(
        x: roadLeft,
        y: i * _tileHeight - _tileHeight,
        width: GameConstants.roadWidth,
        height: _tileHeight,
        index: i,
      );
      _tiles.add(tile);
      add(tile);
    }
  }

  void scroll(double speed, double dt) {
    for (final tile in _tiles) {
      tile.position.y += speed * dt;
      // Loop back to top
      if (tile.position.y > gameRef.size.y + _tileHeight) {
        tile.position.y -= _tileCount * _tileHeight;
      }
    }
  }
}

class _RoadTile extends PositionComponent {
  final double width;
  final double height;
  final int index;

  _RoadTile({
    required double x,
    required double y,
    required this.width,
    required this.height,
    required this.index,
  }) : super(
          size: Vector2(width, height),
          position: Vector2(x, y),
        );

  @override
  void render(Canvas canvas) {
    // Road surface
    final roadPaint = Paint()..color = const Color(0xFF2E2E2E);
    canvas.drawRect(Rect.fromLTWH(0, 0, width, height), roadPaint);

    // Lane dividers
    final dividerPaint = Paint()
      ..color = const Color(0xFFFFEB3B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final laneWidth = width / GameConstants.laneCount;
    for (var i = 1; i < GameConstants.laneCount; i++) {
      final x = laneWidth * i;
      // Dashed line
      var y = 0.0;
      while (y < height) {
        canvas.drawLine(Offset(x, y), Offset(x, y + 30), dividerPaint);
        y += 55;
      }
    }

    // Road edges
    final edgePaint = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawLine(const Offset(0, 0), Offset(0, height), edgePaint);
    canvas.drawLine(Offset(width, 0), Offset(width, height), edgePaint);

    // Shoulder texture
    final shoulderPaint = Paint()..color = const Color(0xFF1A1A1A);
    canvas.drawRect(Rect.fromLTWH(-30, 0, 30, height), shoulderPaint);
    canvas.drawRect(Rect.fromLTWH(width, 0, 30, height), shoulderPaint);
  }
}
