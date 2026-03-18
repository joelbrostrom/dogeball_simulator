class MatchSettings {
  final int friendlyBots;
  final int enemyBots;
  final int initialBalls;
  final double ballSpawnInterval;

  const MatchSettings({
    this.friendlyBots = 2,
    this.enemyBots = 3,
    this.initialBalls = 3,
    this.ballSpawnInterval = 30,
  });

  MatchSettings copyWith({
    int? friendlyBots,
    int? enemyBots,
    int? initialBalls,
    double? ballSpawnInterval,
  }) {
    return MatchSettings(
      friendlyBots: friendlyBots ?? this.friendlyBots,
      enemyBots: enemyBots ?? this.enemyBots,
      initialBalls: initialBalls ?? this.initialBalls,
      ballSpawnInterval: ballSpawnInterval ?? this.ballSpawnInterval,
    );
  }
}
