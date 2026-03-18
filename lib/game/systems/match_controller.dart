import 'package:flame/components.dart';

import '../config/game_enums.dart';
import '../dodgeball_game.dart';
import '../entities/player/player_component.dart';

class MatchController extends Component with HasGameReference<DodgeballGame> {
  MatchState state = MatchState.playing;

  int get leftAlive => _countAlive(Team.left);
  int get rightAlive => _countAlive(Team.right);

  @override
  void update(double dt) {
    super.update(dt);
    if (state != MatchState.playing) return;

    final leftCount = leftAlive;
    final rightCount = rightAlive;

    if (rightCount == 0) {
      state = MatchState.playerVictory;
      game.overlays.add('endgame');
    } else if (leftCount == 0) {
      state = MatchState.playerDefeat;
      game.overlays.add('endgame');
    }
  }

  int _countAlive(Team team) {
    return game.world.children
        .whereType<PlayerComponent>()
        .where((p) => p.team == team && !p.isEliminated)
        .length;
  }

  void reset() {
    state = MatchState.playing;
  }
}
