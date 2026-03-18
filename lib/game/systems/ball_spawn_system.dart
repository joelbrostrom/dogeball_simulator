import 'dart:math';

import 'package:flame/components.dart';

import '../config/game_constants.dart';
import '../config/game_enums.dart';
import '../config/match_settings.dart';
import '../dodgeball_game.dart';
import '../entities/ball/dodgeball_component.dart';

class BallSpawnSystem extends Component with HasGameReference<DodgeballGame> {
  final MatchSettings settings;
  double _timer = 0;
  final Random _rng = Random();

  BallSpawnSystem({required this.settings});

  int get activeBallCount =>
      game.world.children.whereType<DodgeballComponent>().length;

  @override
  void update(double dt) {
    super.update(dt);
    if (game.matchController.state != MatchState.playing) return;

    _timer += dt;
    if (_timer >= settings.ballSpawnInterval) {
      _timer = 0;
      if (activeBallCount < GameConstants.maxBalls) {
        spawnBall();
      }
    }
  }

  void spawnInitialBalls() {
    final midX = GameConstants.courtMidX;
    final midY = GameConstants.courtHeight / 2;
    final count = settings.initialBalls;
    final spacing = 50.0;

    for (int i = 0; i < count; i++) {
      final offsetY = (i - (count - 1) / 2) * spacing;
      final ball = DodgeballComponent(position: Vector2(midX, midY + offsetY));
      game.world.add(ball);
    }
  }

  void spawnBall() {
    final midX = GameConstants.courtMidX;
    final halfZone = GameConstants.ballSpawnZoneWidth / 2;
    final x = midX + (_rng.nextDouble() - 0.5) * halfZone * 2;
    final y =
        GameConstants.courtPadding +
        _rng.nextDouble() *
            (GameConstants.courtHeight - 2 * GameConstants.courtPadding);

    final ball = DodgeballComponent(position: Vector2(x, y));
    game.world.add(ball);
  }

  void reset() {
    _timer = 0;
  }
}
