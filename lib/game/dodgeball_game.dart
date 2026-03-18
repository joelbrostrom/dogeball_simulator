import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';

import 'config/game_constants.dart';
import 'config/game_enums.dart';
import 'config/match_settings.dart';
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
  MatchSettings settings;

  DodgeballGame({this.settings = const MatchSettings()});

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
    ballSpawnSystem = BallSpawnSystem(settings: settings);
    world.add(ballSpawnSystem);

    // Player team (left side)
    final courtH = GameConstants.courtHeight;
    final leftX = GameConstants.courtMidX * 0.3;

    humanPlayer = HumanPlayerComponent(
      team: Team.left,
      position: Vector2(leftX, courtH * 0.5),
    );
    world.add(humanPlayer);

    final friendlyCount = settings.friendlyBots;
    for (int i = 0; i < friendlyCount; i++) {
      final spacing = friendlyCount > 1 ? i / (friendlyCount - 1) : 0.5;
      final botY = courtH * (0.2 + spacing * 0.6);
      world.add(
        BotPlayerComponent(
          team: Team.left,
          position: Vector2(leftX + 40, botY),
          laneIndex: i % 3,
        ),
      );
    }

    // Enemy team (right side)
    final rightX = GameConstants.courtWidth - GameConstants.courtMidX * 0.3;
    final enemyCount = settings.enemyBots;

    for (int i = 0; i < enemyCount; i++) {
      final spacing = enemyCount > 1 ? i / (enemyCount - 1) : 0.5;
      final botY = courtH * (0.2 + spacing * 0.6);
      world.add(
        BotPlayerComponent(
          team: Team.right,
          position: Vector2(rightX, botY),
          laneIndex: i % 3,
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
