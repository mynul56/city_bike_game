const mongoose = require("mongoose");

const gameSessionSchema = new mongoose.Schema(
  {
    userId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: "User",
      required: true,
    },
    city: {
      type: String,
      enum: ["tokyo", "dubai"],
      required: true,
    },
    score: { type: Number, required: true, min: 0 },
    coins: { type: Number, required: true, min: 0 },
    distance: { type: Number, required: true, min: 0 },
    topSpeed: { type: Number, required: true, min: 0 },
    durationSeconds: { type: Number, required: true, min: 0 },
    status: {
      type: String,
      enum: ["started", "finished"],
      default: "started",
    },
    playedAt: { type: Date, default: Date.now },
  },
  { timestamps: true },
);

gameSessionSchema.index({ userId: 1, playedAt: -1 });
gameSessionSchema.index({ score: -1, city: 1 });

module.exports = mongoose.model("GameSession", gameSessionSchema);
