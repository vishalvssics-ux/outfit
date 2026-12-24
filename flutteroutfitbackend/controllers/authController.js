const crypto = require('crypto');
const User = require('../models/User');
const OtpVerification = require('../models/OtpVerification');
const Notification = require('../models/Notification');
const { generateToken } = require('../utils/jwt');
const { sendOtpEmail } = require('../utils/mailer');
const {
  isValidEmail,
  isValidRegistrationPassword,
  isStrongPassword,
  generateOtpCode,
  normalizeUsername,
} = require('../utils/validators');

const buildUniqueUsername = async (fullName, email) => {
  const seed = (fullName || email.split('@')[0] || 'loomauser').replace(/\s+/g, '');
  let candidate = normalizeUsername(seed);
  let exists = await User.findOne({ username: candidate });
  let suffix = 1;

  while (exists) {
    candidate = normalizeUsername(`${seed}${suffix}`);
    exists = await User.findOne({ username: candidate });
    suffix += 1;
  }

  return candidate;
};

// POST /api/auth/register
const register = async (req, res, next) => {
  try {
    const { fullName, email, password, agreeToTerms = true } = req.body;

    if (!fullName || !email || !password) {
      return res.status(400).json({
        success: false,
        message: 'Please fill all fields (fullName, email, password).',
      });
    }

    if (!isValidEmail(email)) {
      return res.status(400).json({
        success: false,
        message: 'Please enter a valid email address.',
      });
    }

    if (!isValidRegistrationPassword(password)) {
      return res.status(400).json({
        success: false,
        message: 'Password must have at least 8 characters and at least one number.',
      });
    }

    if (!agreeToTerms) {
      return res.status(400).json({
        success: false,
        message: 'Please agree to Terms of Service and Privacy Policy.',
      });
    }

    const normalizedEmail = email.trim().toLowerCase();
    const existingUser = await User.findOne({ email: normalizedEmail });
    if (existingUser) {
      return res.status(409).json({
        success: false,
        message: 'An account with this email already exists.',
      });
    }

    const username = await buildUniqueUsername(fullName, normalizedEmail);

    const user = await User.create({
      fullName: fullName.trim(),
      username,
      email: normalizedEmail,
      password,
      agreedToTerms: Boolean(agreeToTerms),
      authProvider: 'local',
    });

    await Notification.create({
      user: user._id,
      title: 'Welcome to Looma!',
      message: 'Start scanning your closet and discover personalized daily outfit picks.',
      type: 'system',
    });

    const token = generateToken(user._id);

    return res.status(201).json({
      success: true,
      message: 'Account created successfully.',
      data: {
        token,
        user: user.toSafeObject(),
      },
    });
  } catch (error) {
    next(error);
  }
};

// POST /api/auth/login
const login = async (req, res, next) => {
  try {
    const { email, password } = req.body;

    if (!email || !password) {
      return res.status(400).json({
        success: false,
        message: 'Please enter both email and password.',
      });
    }

    const normalizedEmail = email.trim().toLowerCase();
    const user = await User.findOne({ email: normalizedEmail }).select('+password');

    if (!user) {
      return res.status(401).json({
        success: false,
        message: 'Invalid email or password.',
      });
    }

    const isMatch = await user.comparePassword(password);
    if (!isMatch) {
      return res.status(401).json({
        success: false,
        message: 'Invalid email or password.',
      });
    }

    user.lastLoginAt = new Date();
    await user.save();

    const token = generateToken(user._id);

    return res.status(200).json({
      success: true,
      message: 'Signed in successfully.',
      data: {
        token,
        user: user.toSafeObject(),
      },
    });
  } catch (error) {
    next(error);
  }
};

// POST /api/auth/social
const socialAuth = async (req, res, next) => {
  try {
    const { provider, email, fullName, providerId, avatarUrl } = req.body;

    if (!['google', 'apple'].includes(provider)) {
      return res.status(400).json({
        success: false,
        message: 'Provider must be either google or apple.',
      });
    }

    if (!email || !isValidEmail(email)) {
      return res.status(400).json({
        success: false,
        message: 'A valid email is required for social sign-in.',
      });
    }

    const normalizedEmail = email.trim().toLowerCase();
    let user = await User.findOne({ email: normalizedEmail });

    if (!user) {
      const displayName = (fullName || normalizedEmail.split('@')[0]).trim();
      const username = await buildUniqueUsername(displayName, normalizedEmail);

      user = await User.create({
        fullName: displayName,
        username,
        email: normalizedEmail,
        authProvider: provider,
        providerId: providerId || null,
        avatarUrl: avatarUrl || '',
        agreedToTerms: true,
      });
    } else {
      user.lastLoginAt = new Date();
      if (avatarUrl && !user.avatarUrl) {
        user.avatarUrl = avatarUrl;
      }
      await user.save();
    }

    const token = generateToken(user._id);

    return res.status(200).json({
      success: true,
      message: `Signed in with ${provider} successfully.`,
      data: {
        token,
        user: user.toSafeObject(),
      },
    });
  } catch (error) {
    next(error);
  }
};

// POST /api/auth/forgot-password
const forgotPassword = async (req, res, next) => {
  try {
    const { email } = req.body;

    if (!email || !isValidEmail(email)) {
      return res.status(400).json({
        success: false,
        message: 'Please enter a valid email address.',
      });
    }

    const normalizedEmail = email.trim().toLowerCase();
    const user = await User.findOne({ email: normalizedEmail });

    if (!user) {
      return res.status(404).json({
        success: false,
        message: 'No Looma account found with that email address.',
      });
    }

    const expiresMinutes = Number(process.env.OTP_EXPIRES_MINUTES) || 10;
    const code = generateOtpCode();
    const expiresAt = new Date(Date.now() + expiresMinutes * 60 * 1000);

    await OtpVerification.deleteMany({ email: normalizedEmail });
    await OtpVerification.create({
      email: normalizedEmail,
      code,
      expiresAt,
      lastSentAt: new Date(),
    });

    const mailResult = await sendOtpEmail({
      to: normalizedEmail,
      code,
      expiresMinutes,
    });

    return res.status(200).json({
      success: true,
      message: `A 6-digit verification code has been sent to ${normalizedEmail}.`,
      data: {
        email: normalizedEmail,
        expiresInMinutes: expiresMinutes,
        resendCooldownSeconds: 42,
        ...(process.env.NODE_ENV !== 'production' && !mailResult.delivered
          ? { devOtp: code }
          : {}),
      },
    });
  } catch (error) {
    next(error);
  }
};

// POST /api/auth/resend-otp
const resendOtp = async (req, res, next) => {
  try {
    const { email } = req.body;

    if (!email || !isValidEmail(email)) {
      return res.status(400).json({
        success: false,
        message: 'Please enter a valid email address.',
      });
    }

    const normalizedEmail = email.trim().toLowerCase();
    const existingOtp = await OtpVerification.findOne({ email: normalizedEmail });

    if (existingOtp) {
      const elapsedSeconds = Math.floor(
        (Date.now() - new Date(existingOtp.lastSentAt).getTime()) / 1000
      );
      if (elapsedSeconds < 30) {
        return res.status(429).json({
          success: false,
          message: `Please wait ${30 - elapsedSeconds} seconds before requesting a new code.`,
        });
      }
    }

    return forgotPassword(req, res, next);
  } catch (error) {
    next(error);
  }
};

// POST /api/auth/verify-otp
const verifyOtp = async (req, res, next) => {
  try {
    const { email, code } = req.body;

    if (!email || !code) {
      return res.status(400).json({
        success: false,
        message: 'Email and 6-digit verification code are required.',
      });
    }

    const normalizedEmail = email.trim().toLowerCase();
    const record = await OtpVerification.findOne({ email: normalizedEmail });

    if (!record) {
      return res.status(400).json({
        success: false,
        message: 'Verification code not found or has expired. Please request a new one.',
      });
    }

    if (record.expiresAt < new Date()) {
      await OtpVerification.deleteOne({ _id: record._id });
      return res.status(400).json({
        success: false,
        message: 'Verification code has expired. Please request a new one.',
      });
    }

    if (record.attempts >= 5) {
      return res.status(429).json({
        success: false,
        message: 'Too many invalid attempts. Please request a new verification code.',
      });
    }

    if (record.code !== String(code).trim()) {
      record.attempts += 1;
      await record.save();
      return res.status(400).json({
        success: false,
        message: 'Invalid verification code.',
      });
    }

    const resetToken = crypto.randomBytes(32).toString('hex');
    record.isVerified = true;
    record.resetToken = resetToken;
    record.resetTokenExpiresAt = new Date(Date.now() + 15 * 60 * 1000);
    await record.save();

    return res.status(200).json({
      success: true,
      message: 'Verification code confirmed.',
      data: {
        email: normalizedEmail,
        resetToken,
      },
    });
  } catch (error) {
    next(error);
  }
};

// POST /api/auth/reset-password
const resetPassword = async (req, res, next) => {
  try {
    const { email, resetToken, newPassword, confirmPassword } = req.body;

    if (!email || !resetToken || !newPassword) {
      return res.status(400).json({
        success: false,
        message: 'Email, resetToken, and newPassword are required.',
      });
    }

    if (confirmPassword !== undefined && newPassword !== confirmPassword) {
      return res.status(400).json({
        success: false,
        message: 'Passwords do not match.',
      });
    }

    if (!isStrongPassword(newPassword)) {
      return res.status(400).json({
        success: false,
        message:
          'Password must be at least 8 characters and include at least one uppercase letter and one number.',
      });
    }

    const normalizedEmail = email.trim().toLowerCase();
    const record = await OtpVerification.findOne({
      email: normalizedEmail,
      resetToken,
      isVerified: true,
    });

    if (!record || !record.resetTokenExpiresAt || record.resetTokenExpiresAt < new Date()) {
      return res.status(400).json({
        success: false,
        message: 'Reset session is invalid or has expired. Please restart password reset.',
      });
    }

    const user = await User.findOne({ email: normalizedEmail }).select('+password');
    if (!user) {
      return res.status(404).json({
        success: false,
        message: 'User account not found.',
      });
    }

    user.password = newPassword;
    await user.save();

    await OtpVerification.deleteMany({ email: normalizedEmail });

    return res.status(200).json({
      success: true,
      message: 'Password updated successfully. Please sign in with your new password.',
    });
  } catch (error) {
    next(error);
  }
};

// POST /api/auth/logout
const logout = async (_req, res) => {
  return res.status(200).json({
    success: true,
    message: 'Logged out successfully.',
  });
};

module.exports = {
  register,
  login,
  socialAuth,
  forgotPassword,
  resendOtp,
  verifyOtp,
  resetPassword,
  logout,
};
