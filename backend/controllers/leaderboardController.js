const Leaderboard = require("../models/Leaderboard");

// GET /api/leaderboard/global
const getGlobalLeaderboard = async (req, res) => {
  const limit = Math.min(parseInt(req.query.limit) || 50, 100);

  const entries = await Leaderboard.find({ city: "global" })
    .sort({ score: -1 })
    .limit(limit)
    .lean();

  res.json({
    success: true,
    entries: entries.map((e, i) => ({ ...e, rank: i + 1 })),
  });
};

// GET /api/leaderboard/city?city=tokyo
const getCityLeaderboard = async (req, res) => {
  const { city } = req.query;
  const validCities = ["tokyo", "dubai"];

  if (!city || !validCities.includes(city)) {
    return res
      .status(400)
      .json({ success: false, message: "City must be one of: tokyo, dubai" });
  }

  const limit = Math.min(parseInt(req.query.limit) || 50, 100);

  const entries = await Leaderboard.find({ city })
    .sort({ score: -1 })
    .limit(limit)
    .lean();

  res.json({
    success: true,
    entries: entries.map((e, i) => ({ ...e, rank: i + 1 })),
  });
};

module.exports = { getGlobalLeaderboard, getCityLeaderboard };
