import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';

import 'config/game_constants.dart';
import 'config/game_enums.dart';
import 'entities/court/court_component.dart';
import 'entities/player/bot_player_component.dart';
import 'entities/player/human_player_component.dart';
import 'systems/ball_spawn_system.dart';
import 'systems/match_controller.dart';

class DodgeballGame extends FlameGame
    with
        HasKeyboardHandlerComponents,
        HasCollisionDetection,
        MouseMovementDetector {
  late MatchController matchController;
  late BallSpawnSystem ballSpawnSystem;
  late HumanPlayerComponent humanPlayer;

  @override
  Future<void> onLoad() async {
    // Fixed-resolution camera showing the full court
    camera.viewfinder.visibleGameSize = Vector2(
      GameConstants.courtWidth,
      GameConstants.courtHeight,
    );
    camera.viewfinder.position = Vector2(
      GameConstants.courtWidth / 2,
      GameConstants.courtHeight / 2,
    );
    camera.viewfinder.anchor = Anchor.center;

    _setupMatch();
  }

  void _setupMatch() {
    // Court
    world.add(CourtComponent());

    // Match controller
    matchController = MatchController();
    world.add(matchController);

    // Ball spawn system
    ballSpawnSystem = BallSpawnSystem();
    world.add(ballSpawnSystem);

    // Player team (left side)
    final courtH = GameConstants.courtHeight;
    final leftX = GameConstants.courtMidX * 0.3;

    humanPlayer = HumanPlayerComponent(
      team: Team.left,
      position: Vector2(leftX, courtH * 0.5),
    );
    world.add(humanPlayer);

    for (int i = 0; i < 2; i++) {
      final botY = courtH * (0.3 + i * 0.4);
      world.add(
        BotPlayerComponent(
          team: Team.left,
          position: Vector2(leftX + 40, botY),
          laneIndex: i,
        ),
      );
    }

    // Enemy team (right side)
    final rightX = GameConstants.courtWidth - GameConstants.courtMidX * 0.3;

    for (int i = 0; i < 3; i++) {
      final botY = courtH * (0.25 + i * 0.25);
      world.add(
        BotPlayerComponent(
          team: Team.right,
          position: Vector2(rightX, botY),
          laneIndex: i,
        ),
      );
    }

    // Initial balls
    ballSpawnSystem.spawnInitialBalls();

    // Show HUD
    overlays.add('hud');
  }

  @override
  void onMouseMove(PointerHoverInfo info) {
    final worldPos = camera.viewfinder.globalToLocal(info.eventPosition.global);
    humanPlayer.updateMousePosition(worldPos);
  }

  void resetMatch() {
    overlays.remove('endgame');
    overlays.remove('hud');

    // Remove all world children except the camera components
    world.removeAll(world.children);

    matchController.reset();
    ballSpawnSystem.reset();

    _setupMatch();
  }
}
