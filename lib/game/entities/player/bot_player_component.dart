import 'dart:math';

import 'package:flame/components.dart';

import '../../config/game_constants.dart';
import '../../config/game_enums.dart';
import '../ball/dodgeball_component.dart';
import 'player_component.dart';

enum BotState { idle, moveToBall, seekPosition, aimAtTarget, chargeThrow }

class BotPlayerComponent extends PlayerComponent {
  BotState _botState = BotState.idle;
  double _stateTimer = 0;
  double _targetChargeTime = 0;
  PlayerComponent? _currentTarget;
  Vector2? _moveTarget;
  final int laneIndex; // 0=front, 1=mid, 2=back for positioning variety
  final Random _rng = Random();

  BotPlayerComponent({
    required super.team,
    required super.position,
    this.laneIndex = 1,
  }) : super(isHuman: false, moveSpeed: GameConstants.botSpeed);

  @override
  void update(double dt) {
    super.update(dt);
    if (isEliminated) return;

    _stateTimer -= dt;

    switch (_botState) {
      case BotState.idle:
        _decideNextAction();
        break;
      case BotState.moveToBall:
        _handleMoveToBall(dt);
        break;
      case BotState.seekPosition:
        _handleSeekPosition(dt);
        break;
      case BotState.aimAtTarget:
        _handleAimAtTarget(dt);
        break;
      case BotState.chargeThrow:
        _handleChargeThrow(dt);
        break;
    }

    clampPosition();
  }

  void _decideNextAction() {
    if (carriedBall == null) {
      final ball = _findNearestFreeBall();
      if (ball != null) {
        _moveTarget = ball.position.clone();
        _botState = BotState.moveToBall;
      } else {
        _goToLanePosition();
      }
    } else {
      final target = _findNearestEnemy();
      if (target != null) {
        _currentTarget = target;
        _botState = BotState.aimAtTarget;
        _stateTimer = GameConstants.botReactionDelay;
      } else {
        _goToLanePosition();
      }
    }
  }

  void _handleMoveToBall(double dt) {
    if (carriedBall != null) {
      _botState = BotState.idle;
      return;
    }

    // Re-check if the ball we're going for is still free
    final ball = _findNearestFreeBall();
    if (ball == null) {
      _botState = BotState.idle;
      return;
    }
    _moveTarget = ball.position.clone();

    _moveToward(_moveTarget!, dt);

    if (position.distanceTo(_moveTarget!) < GameConstants.playerRadius * 2) {
      _botState = BotState.idle;
    }
  }

  void _handleSeekPosition(double dt) {
    if (_moveTarget == null) {
      _botState = BotState.idle;
      return;
    }

    _moveToward(_moveTarget!, dt);

    if (position.distanceTo(_moveTarget!) < 10) {
      _botState = BotState.idle;
      _stateTimer = 0.5 + _rng.nextDouble() * 1.0;
    }
  }

  void _handleAimAtTarget(double dt) {
    if (_currentTarget == null || _currentTarget!.isEliminated) {
      _botState = BotState.idle;
      return;
    }

    if (carriedBall == null) {
      _botState = BotState.idle;
      return;
    }

    // Face the target
    final diff = _currentTarget!.position - position;
    angle = atan2(diff.y, diff.x);

    if (_stateTimer <= 0) {
      _botState = BotState.chargeThrow;
      _targetChargeTime =
          GameConstants.botChargeMin +
          _rng.nextDouble() *
              (GameConstants.botChargeMax - GameConstants.botChargeMin);
      isCharging = true;
      chargeTime = 0;
    }
  }

  void _handleChargeThrow(double dt) {
    if (carriedBall == null) {
      isCharging = false;
      chargeTime = 0;
      _botState = BotState.idle;
      return;
    }

    // Keep facing target while charging
    if (_currentTarget != null && !_currentTarget!.isEliminated) {
      final diff = _currentTarget!.position - position;
      angle = atan2(diff.y, diff.x);
    }

    chargeTime += dt;

    if (chargeTime >= _targetChargeTime) {
      _performThrow();
      _botState = BotState.idle;
      _stateTimer = GameConstants.botReactionDelay;
    }
  }

  void _performThrow() {
    if (carriedBall == null) return;

    final chargeRatio = ((chargeTime - GameConstants.chargeTimeMin) /
            (GameConstants.chargeTimeMax - GameConstants.chargeTimeMin))
        .clamp(0.0, 1.0);
    final speed =
        GameConstants.throwSpeedMin +
        chargeRatio *
            (GameConstants.throwSpeedMax - GameConstants.throwSpeedMin);

    // Add slight inaccuracy
    final inaccuracy =
        (_rng.nextDouble() - 0.5) * 2 * GameConstants.botAimInaccuracy;
    final throwAngle = angle + inaccuracy;
    final direction = Vector2(cos(throwAngle), sin(throwAngle));

    carriedBall!.throwBall(direction, speed);

    isCharging = false;
    chargeTime = 0;
    playerState = PlayerState.throwing;
  }

  void _moveToward(Vector2 target, double dt) {
    final diff = target - position;
    if (diff.length < 2) return;
    final dir = diff.normalized();
    position += dir * moveSpeed * dt;
    angle = atan2(dir.y, dir.x);
    playerState = PlayerState.moving;
  }

  void _goToLanePosition() {
    final courtH = GameConstants.courtHeight;
    final midX = GameConstants.courtMidX;
    final padding = GameConstants.courtPadding;

    double targetX;
    if (team == Team.left) {
      targetX = padding + (midX - 2 * padding) * (0.3 + laneIndex * 0.25);
    } else {
      targetX =
          midX + padding + (midX - 2 * padding) * (0.7 - laneIndex * 0.25);
    }

    final laneY = padding + (courtH - 2 * padding) * ((laneIndex + 1) / 4.0);
    // Add some randomness
    final offsetX = (_rng.nextDouble() - 0.5) * 40;
    final offsetY = (_rng.nextDouble() - 0.5) * 40;

    _moveTarget = Vector2(targetX + offsetX, laneY + offsetY);
    _botState = BotState.seekPosition;
  }

  DodgeballComponent? _findNearestFreeBall() {
    final balls = game.world.children.whereType<DodgeballComponent>().where(
      (b) => b.state == BallState.idleOnGround,
    );

    DodgeballComponent? nearest;
    double nearestDist = double.infinity;

    for (final ball in balls) {
      // Only go for balls reachable on own side (or very near midfield)
      final midX = GameConstants.courtMidX;
      if (team == Team.left &&
          ball.position.x > midX + GameConstants.playerRadius) {
        continue;
      }
      if (team == Team.right &&
          ball.position.x < midX - GameConstants.playerRadius) {
        continue;
      }

      final dist = position.distanceTo(ball.position);
      if (dist < nearestDist) {
        nearestDist = dist;
        nearest = ball;
      }
    }
    return nearest;
  }

  PlayerComponent? _findNearestEnemy() {
    final enemies = game.world.children.whereType<PlayerComponent>().where(
      (p) => p.team != team && !p.isEliminated,
    );

    PlayerComponent? nearest;
    double nearestDist = double.infinity;

    for (final enemy in enemies) {
      final dist = position.distanceTo(enemy.position);
      if (dist < nearestDist) {
        nearestDist = dist;
        nearest = enemy;
      }
    }
    return nearest;
  }
}
