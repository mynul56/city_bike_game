const express = require("express");
const router = express.Router();

const {
  getGlobalLeaderboard,
  getCityLeaderboard,
} = require("../controllers/leaderboardController");
const { leaderboardLimiter } = require("../middleware/rateLimiter");

router.get("/global", leaderboardLimiter, getGlobalLeaderboard);
router.get("/city", leaderboardLimiter, getCityLeaderboard);

module.exports = router;
