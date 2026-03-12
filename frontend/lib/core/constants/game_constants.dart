/// Game-wide constants for City Bike Race.
class GameConstants {
  GameConstants._();

  // ── Lane System ──────────────────────────────────────────────────────────
  static const int laneCount = 3;
  static const double roadWidth = 330.0;

  // ── Speed (logical pixels / second) ─────────────────────────────────────
  static const double initialSpeed = 200.0;
  static const double maxSpeed = 600.0;
  static const double speedIncrement = 30.0;
  static const double speedIncreaseInterval = 10.0; // seconds

  // ── Lane Transition ──────────────────────────────────────────────────────
  static const double laneTransitionDuration = 0.20; // seconds
  static const double boostMultiplier = 1.5;
  static const double brakeMultiplier = 0.65;
  static const double boostDuration = 1.5; // seconds

  // ── Spawning ─────────────────────────────────────────────────────────────
  static const double trafficSpawnInterval = 2.0;
  static const double minTrafficSpawnInterval = 0.8;
  static const double coinSpawnInterval = 1.5;

  // ── Scoring ──────────────────────────────────────────────────────────────
  static const int coinValue = 10;
  static const int scoreInterval = 1; // points per 0.5 s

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
