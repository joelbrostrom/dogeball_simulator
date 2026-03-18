import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter/material.dart' show Colors;

import '../../config/game_constants.dart';

class CourtComponent extends PositionComponent {
  CourtComponent()
      : super(
          size: Vector2(GameConstants.courtWidth, GameConstants.courtHeight),
          position: Vector2.zero(),
          anchor: Anchor.topLeft,
        );

  late final Paint _leftHalfPaint;
  late final Paint _rightHalfPaint;
  late final Paint _linePaint;
  late final Paint _boundaryPaint;
  late final Paint _centerCirclePaint;

  @override
  Future<void> onLoad() async {
    _leftHalfPaint = Paint()..color = const Color(0xFFE3F2FD);
    _rightHalfPaint = Paint()..color = const Color(0xFFFFEBEE);
    _linePaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;
    _boundaryPaint = Paint()
      ..color = const Color(0xFF455A64)
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke;
    _centerCirclePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.5)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
  }

  @override
  void render(Canvas canvas) {
    final w = GameConstants.courtWidth;
    final h = GameConstants.courtHeight;
    final midX = w / 2;

    // Left half (blue team)
    canvas.drawRect(Rect.fromLTWH(0, 0, midX, h), _leftHalfPaint);

    // Right half (red team)
    canvas.drawRect(Rect.fromLTWH(midX, 0, midX, h), _rightHalfPaint);

    // Midfield line
    canvas.drawLine(Offset(midX, 0), Offset(midX, h), _linePaint);

    // Center circle
    canvas.drawCircle(Offset(midX, h / 2), 50, _centerCirclePaint);

    // Boundary
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), _boundaryPaint);
  }
}
