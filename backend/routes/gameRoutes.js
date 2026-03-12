const express = require("express");
const router = express.Router();

const {
  startSession,
  finishSession,
} = require("../controllers/gameController");
const { protect } = require("../middleware/authMiddleware");
const { gameLimiter } = require("../middleware/rateLimiter");
const { validate, finishSessionRules } = require("../middleware/validation");

router.post("/start", protect, gameLimiter, startSession);
router.post(
  "/finish",
  protect,
  gameLimiter,
  finishSessionRules,
  validate,
  finishSession,
);

module.exports = router;
