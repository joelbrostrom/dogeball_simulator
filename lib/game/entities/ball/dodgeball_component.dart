import 'dart:ui';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';

import '../../config/game_constants.dart';
import '../../config/game_enums.dart';
import '../player/player_component.dart';

class DodgeballComponent extends PositionComponent with CollisionCallbacks {
  BallState state = BallState.idleOnGround;
  PlayerComponent? holder;
  PlayerComponent? thrownBy;
  Team? thrownByTeam;
  Vector2 velocity = Vector2.zero();
  double _throwerIgnoreTimer = 0;

  late final Paint _idlePaint;
  late final Paint _thrownPaint;
  late final Paint _carriedPaint;

  DodgeballComponent({required Vector2 position})
    : super(
        position: position,
        size: Vector2.all(GameConstants.ballRadius * 2),
        anchor: Anchor.center,
      );

  @override
  Future<void> onLoad() async {
    _idlePaint = Paint()..color = const Color(0xFFFDD835);
    _thrownPaint = Paint()..color = const Color(0xFFFF6F00);
    _carriedPaint = Paint()..color = const Color(0xFFFDD835);

    add(CircleHitbox()..isSolid = true);
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (_throwerIgnoreTimer > 0) {
      _throwerIgnoreTimer -= dt;
    }

    switch (state) {
      case BallState.carried:
        if (holder != null && !holder!.isEliminated) {
          final dir = Vector2(1, 0)..rotate(holder!.angle);
          position.setFrom(
            holder!.position +
                dir *
                    (GameConstants.playerRadius + GameConstants.ballRadius + 4),
          );
        }
        break;

      case BallState.thrown:
        position += velocity * dt;
        velocity.scale(GameConstants.ballDrag);

        // Clamp to court bounds
        position.x = position.x.clamp(0, GameConstants.courtWidth);
        position.y = position.y.clamp(0, GameConstants.courtHeight);

        if (velocity.length < GameConstants.ballStopThreshold) {
          _settle();
        }
        break;

      case BallState.idleOnGround:
        break;
    }
  }

  @override
  void render(Canvas canvas) {
    final Paint paint;
    switch (state) {
      case BallState.idleOnGround:
        paint = _idlePaint;
        break;
      case BallState.carried:
        paint = _carriedPaint;
        break;
      case BallState.thrown:
        paint = _thrownPaint;
        break;
    }

    canvas.drawCircle(
      Offset(GameConstants.ballRadius, GameConstants.ballRadius),
      GameConstants.ballRadius,
      paint,
    );

    if (state == BallState.thrown) {
      final trailPaint =
          Paint()..color = const Color(0xFFFF6F00).withValues(alpha: 0.3);
      canvas.drawCircle(
        Offset(GameConstants.ballRadius, GameConstants.ballRadius),
        GameConstants.ballRadius + 3,
        trailPaint,
      );
    }
  }

  void pickup(PlayerComponent player) {
    state = BallState.carried;
    holder = player;
    thrownBy = null;
    thrownByTeam = null;
    velocity = Vector2.zero();
    player.carriedBall = this;
  }

  void throwBall(Vector2 direction, double speed) {
    if (holder == null) return;
    state = BallState.thrown;
    thrownBy = holder;
    thrownByTeam = holder!.team;
    _throwerIgnoreTimer = GameConstants.throwerIgnoreTime;

    final dir = direction.normalized();
    velocity = dir * speed;

    // Spawn slightly ahead of thrower
    position.setFrom(
      holder!.position +
          dir * (GameConstants.playerRadius + GameConstants.ballRadius + 10),
    );

    holder!.carriedBall = null;
    holder = null;
  }

  void drop() {
    state = BallState.idleOnGround;
    if (holder != null) {
      holder!.carriedBall = null;
    }
    holder = null;
    velocity = Vector2.zero();
  }

  bool get canHit => state == BallState.thrown && _throwerIgnoreTimer <= 0;

  bool shouldIgnorePlayer(PlayerComponent player) {
    return _throwerIgnoreTimer > 0 && player == thrownBy;
  }

  void _settle() {
    state = BallState.idleOnGround;
    velocity = Vector2.zero();
    thrownBy = null;
    thrownByTeam = null;
  }
}
