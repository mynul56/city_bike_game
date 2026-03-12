const mongoose = require("mongoose");

const profileSchema = new mongoose.Schema(
  {
    userId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: "User",
      unique: true,
      required: true,
    },
    totalGames: { type: Number, default: 0 },
    totalDistance: { type: Number, default: 0 },
    totalCoinsEarned: { type: Number, default: 0 },
    favCity: { type: String, enum: ["tokyo", "dubai"], default: "tokyo" },
    achievements: [
      {
        id: String,
        unlockedAt: { type: Date, default: Date.now },
      },
    ],
  },
  { timestamps: true },
);

module.exports = mongoose.model("Profile", profileSchema);
