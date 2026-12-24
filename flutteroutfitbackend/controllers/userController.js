const User = require('../models/User');
const Clothing = require('../models/Clothing');
const Outfit = require('../models/Outfit');
const {
  isValidEmail,
  isStrongPassword,
  normalizeUsername,
} = require('../utils/validators');

// GET /api/users/profile
const getProfile = async (req, res, next) => {
  try {
    const userId = req.user._id;

    const [itemsCount, outfitsCount, savedOutfitsCount] = await Promise.all([
      Clothing.countDocuments({ user: userId }),
      Outfit.countDocuments({ user: userId }),
      Outfit.countDocuments({ user: userId, isSaved: true }),
    ]);

    return res.status(200).json({
      success: true,
      data: {
        user: req.user.toSafeObject(),
        stats: {
          items: itemsCount,
          outfits: outfitsCount,
          saved: savedOutfitsCount,
        },
        availableStyleTags: User.ALLOWED_STYLE_TAGS,
      },
    });
  } catch (error) {
    next(error);
  }
};

// PUT /api/users/profile
const updateProfile = async (req, res, next) => {
  try {
    const { fullName, username, email, bio, styleTags, styleTitle, avatarUrl } = req.body;
    const user = await User.findById(req.user._id);

    if (!user) {
      return res.status(404).json({
        success: false,
        message: 'User not found.',
      });
    }

    if (fullName !== undefined) {
      if (!String(fullName).trim()) {
        return res.status(400).json({
          success: false,
          message: 'Full name cannot be empty.',
        });
      }
      user.fullName = String(fullName).trim();
    }

    if (email !== undefined) {
      const normalizedEmail = String(email).trim().toLowerCase();
      if (!isValidEmail(normalizedEmail)) {
        return res.status(400).json({
          success: false,
          message: 'Please enter a valid email address.',
        });
      }
      if (normalizedEmail !== user.email) {
        const emailExists = await User.findOne({ email: normalizedEmail });
        if (emailExists) {
          return res.status(409).json({
            success: false,
            message: 'That email address is already in use.',
          });
        }
        user.email = normalizedEmail;
      }
    }

    if (username !== undefined) {
      const normalized = normalizeUsername(username);
      if (normalized !== user.username) {
        const usernameExists = await User.findOne({ username: normalized });
        if (usernameExists) {
          return res.status(409).json({
            success: false,
            message: 'That username is already taken.',
          });
        }
        user.username = normalized;
      }
    }

    if (bio !== undefined) {
      user.bio = String(bio).trim();
    }

    if (styleTitle !== undefined) {
      user.styleTitle = String(styleTitle).trim();
    }

    if (avatarUrl !== undefined) {
      user.avatarUrl = String(avatarUrl).trim();
    }

    if (Array.isArray(styleTags)) {
      user.styleTags = styleTags
        .map((tag) => String(tag).trim())
        .filter(Boolean);
    }

    await user.save();

    return res.status(200).json({
      success: true,
      message: 'Profile updated successfully.',
      data: {
        user: user.toSafeObject(),
      },
    });
  } catch (error) {
    next(error);
  }
};

// POST /api/users/profile/photo
const uploadProfilePhoto = async (req, res, next) => {
  try {
    if (!req.file) {
      return res.status(400).json({
        success: false,
        message: 'Please upload a photo file under the "photo" field.',
      });
    }

    const avatarUrl = `/uploads/avatars/${req.file.filename}`;
    const user = await User.findByIdAndUpdate(
      req.user._id,
      { avatarUrl },
      { new: true }
    );

    return res.status(200).json({
      success: true,
      message: 'Profile photo updated successfully.',
      data: {
        avatarUrl,
        user: user.toSafeObject(),
      },
    });
  } catch (error) {
    next(error);
  }
};

// PATCH /api/users/preferences
const updatePreferences = async (req, res, next) => {
  try {
    const { dailyOutfitAlerts, styleTags, styleTitle } = req.body;
    const updates = {};

    if (typeof dailyOutfitAlerts === 'boolean') {
      updates.dailyOutfitAlerts = dailyOutfitAlerts;
    }

    if (Array.isArray(styleTags)) {
      updates.styleTags = styleTags
        .map((tag) => String(tag).trim())
        .filter(Boolean);
    }

    if (styleTitle !== undefined) {
      updates.styleTitle = String(styleTitle).trim();
    }

    const user = await User.findByIdAndUpdate(req.user._id, updates, {
      new: true,
      runValidators: true,
    });

    return res.status(200).json({
      success: true,
      message: 'Preferences updated successfully.',
      data: {
        user: user.toSafeObject(),
      },
    });
  } catch (error) {
    next(error);
  }
};

// PUT /api/users/change-password
const changePassword = async (req, res, next) => {
  try {
    const { currentPassword, newPassword, confirmPassword } = req.body;

    if (!newPassword) {
      return res.status(400).json({
        success: false,
        message: 'New password is required.',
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

    const user = await User.findById(req.user._id).select('+password');
    if (!user) {
      return res.status(404).json({
        success: false,
        message: 'User not found.',
      });
    }

    if (currentPassword && user.password) {
      const isMatch = await user.comparePassword(currentPassword);
      if (!isMatch) {
        return res.status(401).json({
          success: false,
          message: 'Current password is incorrect.',
        });
      }
    }

    user.password = newPassword;
    await user.save();

    return res.status(200).json({
      success: true,
      message: 'Password updated successfully.',
    });
  } catch (error) {
    next(error);
  }
};

module.exports = {
  getProfile,
  updateProfile,
  uploadProfilePhoto,
  updatePreferences,
  changePassword,
};
