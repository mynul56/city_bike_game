const User = require("../models/User");
const Profile = require("../models/Profile");
const tokenService = require("../services/tokenService");
const logger = require("../config/logger");

// POST /api/auth/register
const register = async (req, res) => {
  const { username, email, password } = req.body;

  const existing = await User.findOne({ $or: [{ email }, { username }] });
  if (existing) {
    return res.status(409).json({
      success: false,
      message:
        existing.email === email
          ? "Email already in use"
          : "Username already taken",
    });
  }

  const user = new User({ username, email, passwordHash: password });
  await user.save();

  // Create profile
  await Profile.create({ userId: user._id });

  const token = tokenService.sign(user._id);
  logger.info(`New user registered: ${user.username} (${user._id})`);

  res.status(201).json({
    success: true,
    token,
    user: user.toJSON(),
  });
};

// POST /api/auth/login
const login = async (req, res) => {
  const { email, password } = req.body;

  const user = await User.findOne({ email, isActive: true }).select(
    "+passwordHash",
  );
  if (!user) {
    return res
      .status(401)
      .json({ success: false, message: "Invalid credentials" });
  }

  const isMatch = await user.comparePassword(password);
  if (!isMatch) {
    return res
      .status(401)
      .json({ success: false, message: "Invalid credentials" });
  }

  const token = tokenService.sign(user._id);
  logger.info(`User logged in: ${user.username}`);

  res.json({
    success: true,
    token,
    user: user.toJSON(),
  });
};

// GET /api/auth/profile
const getProfile = async (req, res) => {
  // req.user is populated by the protect middleware
  res.json({ success: true, user: req.user.toJSON() });
};

module.exports = { register, login, getProfile };
