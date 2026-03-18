import 'dart:math';

import 'package:flame/components.dart';
import 'package:flutter/services.dart';

import '../../config/game_constants.dart';
import '../../config/game_enums.dart';
import 'player_component.dart';

class HumanPlayerComponent extends PlayerComponent with KeyboardHandler {
  final Set<LogicalKeyboardKey> _pressedKeys = {};
  Vector2 _mouseWorldPos = Vector2.zero();
  bool _spaceHeld = false;

  HumanPlayerComponent({required super.team, required super.position})
    : super(isHuman: true, moveSpeed: GameConstants.playerSpeed);

  void updateMousePosition(Vector2 worldPos) {
    _mouseWorldPos = worldPos;
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (isEliminated) return;

    // Aim toward mouse
    final diff = _mouseWorldPos - position;
    if (diff.length > 1) {
      angle = atan2(diff.y, diff.x);
    }

    // Charging logic
    if (_spaceHeld && carriedBall != null) {
      if (!isCharging) {
        isCharging = true;
        chargeTime = 0;
        playerState = PlayerState.charging;
      }
      chargeTime = (chargeTime + dt).clamp(0, GameConstants.chargeTimeMax);
    }

    // Movement (disabled while charging)
    if (!isCharging) {
      final moveDir = Vector2.zero();
      if (_pressedKeys.contains(LogicalKeyboardKey.keyW)) moveDir.y -= 1;
      if (_pressedKeys.contains(LogicalKeyboardKey.keyS)) moveDir.y += 1;
      if (_pressedKeys.contains(LogicalKeyboardKey.keyA)) moveDir.x -= 1;
      if (_pressedKeys.contains(LogicalKeyboardKey.keyD)) moveDir.x += 1;

      if (moveDir.length > 0) {
        moveDir.normalize();
        position += moveDir * moveSpeed * dt;
        playerState = PlayerState.moving;
      } else {
        playerState = PlayerState.idle;
      }
    }

    clampPosition();
  }

  @override
  bool onKeyEvent(KeyEvent event, Set<LogicalKeyboardKey> keysPressed) {
    _pressedKeys.clear();
    _pressedKeys.addAll(keysPressed);

    if (isEliminated) return false;

    if (event is KeyDownEvent && event.logicalKey == LogicalKeyboardKey.space) {
      if (carriedBall != null) {
        _spaceHeld = true;
      }
    }

    if (event is KeyUpEvent && event.logicalKey == LogicalKeyboardKey.space) {
      if (_spaceHeld && isCharging && carriedBall != null) {
        _performThrow();
      }
      _spaceHeld = false;
      isCharging = false;
      chargeTime = 0;
      playerState = PlayerState.idle;
    }

    return false;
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

    final direction = Vector2(cos(angle), sin(angle));
    carriedBall!.throwBall(direction, speed);

    playerState = PlayerState.throwing;
    isCharging = false;
    chargeTime = 0;
  }
}
