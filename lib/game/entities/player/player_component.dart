import 'dart:math';
import 'dart:ui';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart' show Colors;

import '../../config/game_constants.dart';
import '../../config/game_enums.dart';
import '../../dodgeball_game.dart';
import '../ball/dodgeball_component.dart';

abstract class PlayerComponent extends PositionComponent
    with HasGameReference<DodgeballGame>, CollisionCallbacks {
  final Team team;
  final bool isHuman;

  PlayerState playerState = PlayerState.idle;
  bool isEliminated = false;
  DodgeballComponent? carriedBall;
  bool isCharging = false;
  double chargeTime = 0;
  double moveSpeed;

  late final Paint _bodyPaint;
  late final Paint _directionPaint;
  late final Paint _chargePaint;
  late final Paint _outlinePaint;

  PlayerComponent({
    required this.team,
    required this.isHuman,
    required Vector2 position,
    required this.moveSpeed,
  }) : super(
         position: position,
         size: Vector2.all(GameConstants.playerRadius * 2),
         anchor: Anchor.center,
       );

  @override
  Future<void> onLoad() async {
    final color =
        team == Team.left ? const Color(0xFF1565C0) : const Color(0xFFC62828);
    _bodyPaint = Paint()..color = color;
    _directionPaint = Paint()..color = Colors.white;
    _chargePaint =
        Paint()
          ..color = const Color(0xFFFFD600)
          ..strokeWidth = 3
          ..style = PaintingStyle.stroke;
    _outlinePaint =
        Paint()
          ..color = Colors.white.withValues(alpha: 0.6)
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke;

    add(CircleHitbox()..isSolid = true);
  }

  @override
  void render(Canvas canvas) {
    if (isEliminated) return;

    final center = Offset(
      GameConstants.playerRadius,
      GameConstants.playerRadius,
    );

    // Body circle
    canvas.drawCircle(center, GameConstants.playerRadius, _bodyPaint);
    canvas.drawCircle(center, GameConstants.playerRadius, _outlinePaint);

    // Direction indicator (triangle pointing in facing direction)
    final dirLength = GameConstants.playerRadius + 6;
    final tipX = center.dx + cos(angle) * dirLength;
    final tipY = center.dy + sin(angle) * dirLength;
    final leftX = center.dx + cos(angle + 2.5) * 8;
    final leftY = center.dy + sin(angle + 2.5) * 8;
    final rightX = center.dx + cos(angle - 2.5) * 8;
    final rightY = center.dy + sin(angle - 2.5) * 8;

    final path =
        Path()
          ..moveTo(tipX, tipY)
          ..lineTo(leftX, leftY)
          ..lineTo(rightX, rightY)
          ..close();
    canvas.drawPath(path, _directionPaint);

    // Charge arc
    if (isCharging) {
      final chargeRatio = (chargeTime / GameConstants.chargeTimeMax).clamp(
        0.0,
        1.0,
      );
      final sweepAngle = chargeRatio * 2 * pi;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: GameConstants.playerRadius + 5),
        angle - pi / 2,
        sweepAngle,
        false,
        _chargePaint,
      );
    }

    // Human player highlight ring
    if (isHuman) {
      final highlightPaint =
          Paint()
            ..color = const Color(0xFF64FFDA).withValues(alpha: 0.7)
            ..strokeWidth = 2
            ..style = PaintingStyle.stroke;
      canvas.drawCircle(center, GameConstants.playerRadius + 3, highlightPaint);
    }
  }

  void clampPosition() {
    final r = GameConstants.playerRadius;
    final courtW = GameConstants.courtWidth;
    final courtH = GameConstants.courtHeight;
    final midX = GameConstants.courtMidX;

    position.y = position.y.clamp(r, courtH - r);

    if (team == Team.left) {
      position.x = position.x.clamp(r, midX - r);
    } else {
      position.x = position.x.clamp(midX + r, courtW - r);
    }
  }

  void eliminate() {
    isEliminated = true;
    playerState = PlayerState.eliminated;
    isCharging = false;
    chargeTime = 0;

    if (carriedBall != null) {
      carriedBall!.drop();
      carriedBall = null;
    }

    removeAll(children.whereType<CircleHitbox>());
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);
    if (isEliminated) return;

    if (other is DodgeballComponent) {
      // Pickup idle ball
      if (other.state == BallState.idleOnGround && carriedBall == null) {
        other.pickup(this);
      }
      // Hit by thrown ball
      else if (other.canHit &&
          other.thrownByTeam != team &&
          !other.shouldIgnorePlayer(this)) {
        eliminate();
        other.drop();
      }
    }
  }
}
