/// Game-wide constants for City Bike Race — NFS edition.
class GameConstants {
  GameConstants._();

  // ── Lane System ──────────────────────────────────────────────────────────
  static const int laneCount = 4;
  static const double roadWidth = 400.0;

  // ── Speed (logical pixels / second) ─────────────────────────────────────
  static const double initialSpeed = 280.0;
  static const double maxSpeed = 900.0;
  static const double speedIncrement = 40.0;
  static const double speedIncreaseInterval = 7.0; // seconds

  // ── Lane Transition ──────────────────────────────────────────────────────
  static const double laneTransitionDuration = 0.14; // seconds
  static const double boostMultiplier = 1.65;
  static const double brakeMultiplier = 0.55;
  static const double brakeDuration = 1.5; // seconds
  static const double boostDuration = 3.0; // seconds (legacy)

  // ── Nitro System ─────────────────────────────────────────────────────────
  static const double nitroMax = 100.0;
  static const double nitroDrainRate = 22.0; // units/sec while active
  static const double nitroRechargeRate = 8.0; // units/sec when idle
  static const double nitroMinToActivate = 15.0;

  // ── Gear System ──────────────────────────────────────────────────────────
  static const int maxGear = 6;
  // Speed thresholds (px/s) above which each gear engages
  static const List<double> gearThresholds = [0, 330, 460, 580, 690, 790];

  // ── Near Miss ────────────────────────────────────────────────────────────
  static const double nearMissRadius = 20.0; // extra clearance margin (px)
  static const int nearMissBasePoints = 75;
  static const int nearMissComboBonus = 25; // extra per consecutive near miss
  static const double nearMissCooldown = 0.6; // seconds between credits

  // ── Spawning ─────────────────────────────────────────────────────────────
  static const double trafficSpawnInterval = 1.8;
  static const double minTrafficSpawnInterval = 0.55;
  static const double coinSpawnInterval = 1.2;

  // ── Scoring ──────────────────────────────────────────────────────────────
  static const int coinValue = 10;
  static const int scoreInterval = 2; // points per 0.5 s

  // ── Player Bike ──────────────────────────────────────────────────────────
  static const double playerWidth = 38.0;
  static const double playerHeight = 80.0;

  // ── Traffic Vehicles ─────────────────────────────────────────────────────
  static const double carWidth = 44.0;
  static const double carHeight = 80.0;
  static const double truckWidth = 48.0;
  static const double truckHeight = 110.0;
  static const double busWidth = 50.0;
  static const double busHeight = 120.0;

  // ── Coin ─────────────────────────────────────────────────────────────────
  static const double coinSize = 24.0;

  // ── City IDs ─────────────────────────────────────────────────────────────
  static const String cityTokyo = 'tokyo';
  static const String cityDubai = 'dubai';

  // ── Road Tile ────────────────────────────────────────────────────────────
  static const int roadTileCount = 4;

  // ── Admob IDs (replace with real IDs before publishing) ──────────────────
  static const String admobAppIdAndroid = 'ca-app-pub-3940256099942544~3347511713';
  static const String admobAppIdIos = 'ca-app-pub-3940256099942544~1458002511';
  static const String interstitialAdUnitAndroid = 'ca-app-pub-3940256099942544/1033173712';
  static const String interstitialAdUnitIos = 'ca-app-pub-3940256099942544/4411468910';
  static const String rewardedAdUnitAndroid = 'ca-app-pub-3940256099942544/5224354917';
  static const String rewardedAdUnitIos = 'ca-app-pub-3940256099942544/1712485313';
}
