const GameSession = require("../models/GameSession");
const User = require("../models/User");
const Leaderboard = require("../models/Leaderboard");
const Profile = require("../models/Profile");
const logger = require("../config/logger");

// POST /api/game/start
const startSession = async (req, res) => {
  const { city } = req.body;
  const validCities = ["tokyo", "dubai"];

  if (!city || !validCities.includes(city)) {
    return res.status(400).json({ success: false, message: "Invalid city" });
  }

  const session = await GameSession.create({
    userId: req.user._id,
    city,
    score: 0,
    coins: 0,
    distance: 0,
    topSpeed: 0,
    durationSeconds: 0,
    status: "started",
  });

  res.status(201).json({
    success: true,
    sessionId: session._id,
  });
};

// POST /api/game/finish
const finishSession = async (req, res) => {
  const { sessionId, score, coins, distance, topSpeed, durationSeconds } =
    req.body;

  const session = await GameSession.findOne({
    _id: sessionId,
    userId: req.user._id,
    status: "started",
  });

  if (!session) {
    return res
      .status(404)
      .json({ success: false, message: "Session not found" });
  }

  // Update session
  session.score = score;
  session.coins = coins;
  session.distance = distance;
  session.topSpeed = topSpeed;
  session.durationSeconds = durationSeconds;
  session.status = "finished";
  session.playedAt = new Date();
  await session.save();

  // Update user stats
  const user = await User.findById(req.user._id);
  if (score > user.highScore) {
    user.highScore = score;
  }
  user.totalCoins += coins;
  await user.save();

  // Update profile
  await Profile.findOneAndUpdate(
    { userId: req.user._id },
    {
      $inc: { totalGames: 1, totalDistance: distance, totalCoinsEarned: coins },
    },
    { upsert: true },
  );

  // Upsert leaderboard (global)
  await _upsertLeaderboard(req.user, score, coins, distance, "global");

  // Upsert leaderboard (city-specific)
  await _upsertLeaderboard(req.user, score, coins, distance, session.city);

  logger.info(
    `Session finished: user=${req.user.username} score=${score} city=${session.city}`,
  );

  res.json({
    success: true,
    session: session.toObject(),
    isNewHighScore: score === user.highScore,
  });
};

// ── Helpers ───────────────────────────────────────────────────────────────────
async function _upsertLeaderboard(user, score, coins, distance, city) {
  const existing = await Leaderboard.findOne({ userId: user._id, city });
  if (!existing || score > existing.score) {
    await Leaderboard.findOneAndUpdate(
      { userId: user._id, city },
      {
        userId: user._id,
        username: user.username,
        avatarUrl: user.avatarUrl,
        score,
        coins,
        distance,
        city,
        achievedAt: new Date(),
      },
      { upsert: true, new: true },
    );
  }
}

module.exports = { startSession, finishSession };
