const { validationResult, body } = require("express-validator");

// ── Reusable validation middleware ────────────────────────────────────────────
const validate = (req, res, next) => {
  const errors = validationResult(req);
  if (!errors.isEmpty()) {
    return res.status(400).json({
      success: false,
      message: "Validation failed",
      errors: errors.array().map((e) => ({ field: e.path, message: e.msg })),
    });
  }
  next();
};

// ── Register rules ────────────────────────────────────────────────────────────
const registerRules = [
  body("username")
    .trim()
    .isLength({ min: 3, max: 24 })
    .withMessage("Username must be 3-24 characters")
    .matches(/^[a-zA-Z0-9_]+$/)
    .withMessage("Username may only contain letters, numbers, and underscores"),
  body("email")
    .trim()
    .isEmail()
    .normalizeEmail()
    .withMessage("Valid email is required"),
  body("password")
    .isLength({ min: 8 })
    .withMessage("Password must be at least 8 characters"),
];

// ── Login rules ───────────────────────────────────────────────────────────────
const loginRules = [
  body("email")
    .trim()
    .isEmail()
    .normalizeEmail()
    .withMessage("Valid email is required"),
  body("password").notEmpty().withMessage("Password is required"),
];

// ── Finish game session rules ─────────────────────────────────────────────────
const finishSessionRules = [
  body("sessionId").notEmpty().withMessage("sessionId is required"),
  body("score")
    .isInt({ min: 0 })
    .withMessage("score must be a non-negative integer"),
  body("coins")
    .isInt({ min: 0 })
    .withMessage("coins must be a non-negative integer"),
  body("distance")
    .isFloat({ min: 0 })
    .withMessage("distance must be a non-negative number"),
  body("topSpeed")
    .isFloat({ min: 0 })
    .withMessage("topSpeed must be a non-negative number"),
  body("durationSeconds")
    .isInt({ min: 0 })
    .withMessage("durationSeconds must be a non-negative integer"),
];

module.exports = { validate, registerRules, loginRules, finishSessionRules };
