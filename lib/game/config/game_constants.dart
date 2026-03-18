class GameConstants {
  // Court
  static const double courtWidth = 1200;
  static const double courtHeight = 600;
  static double get courtMidX => courtWidth / 2;

  // Player
  static const double playerRadius = 18;
  static const double playerSpeed = 200;
  static const double botSpeed = 160;

  // Throw
  static const double throwSpeedMin = 250;
  static const double throwSpeedMax = 700;
  static const double chargeTimeMin = 0.1;
  static const double chargeTimeMax = 1.8;

  // Ball
  static const double ballRadius = 8;
  static const double ballDrag = 0.97;
  static const double ballStopThreshold = 30;
  static const double throwerIgnoreTime = 0.15;

  // Spawning
  static const int initialBallCount = 3;
  static const int maxBalls = 10;
  static const double ballSpawnInterval = 30;
  static const double ballSpawnZoneWidth = 100;

  // Teams
  static const int playersPerTeam = 3;

  // Bot AI
  static const double botChargeMin = 0.3;
  static const double botChargeMax = 1.2;
  static const double botAimInaccuracy = 0.09; // radians (~5 degrees)
  static const double botReactionDelay = 0.3;

  // Court padding from edges for spawn positions
  static const double courtPadding = 40;
}
