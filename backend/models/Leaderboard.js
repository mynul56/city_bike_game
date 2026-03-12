const mongoose = require("mongoose");

const leaderboardSchema = new mongoose.Schema(
  {
    userId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: "User",
      required: true,
    },
    username: { type: String, required: true },
    avatarUrl: { type: String, default: null },
    score: { type: Number, required: true, min: 0 },
    coins: { type: Number, required: true, min: 0 },
    distance: { type: Number, required: true, min: 0 },
    city: {
      type: String,
      enum: ["tokyo", "dubai", "global"],
      default: "global",
    },
    achievedAt: { type: Date, default: Date.now },
  },
  { timestamps: true },
);

// One entry per user per city (upsert pattern)
leaderboardSchema.index({ userId: 1, city: 1 }, { unique: true });
leaderboardSchema.index({ score: -1, city: 1 });

module.exports = mongoose.model("Leaderboard", leaderboardSchema);
