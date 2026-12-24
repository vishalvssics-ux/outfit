const Clothing = require('../models/Clothing');
const Outfit = require('../models/Outfit');
const Pairing = require('../models/Pairing');
const { buildAiOutfitFromCloset } = require('./outfitController');

const getGreeting = (fullName) => {
  const firstName = String(fullName || 'there').trim().split(' ')[0];
  const hour = new Date().getHours();
  if (hour < 12) return `Good morning, ${firstName}`;
  if (hour < 17) return `Good afternoon, ${firstName}`;
  return `Good evening, ${firstName}`;
};

// GET /api/home
const getHomeDashboard = async (req, res, next) => {
  try {
    const userId = req.user._id;

    let [todaysPick, pairings, itemsCount, wornItemsCount, outfitsCount, savedCount] =
      await Promise.all([
        Outfit.findOne({ user: userId, isAiPick: true })
          .populate('items')
          .sort('-createdAt'),
        Pairing.find({ user: userId }).populate('matchedItems').sort('-createdAt').limit(4),
        Clothing.countDocuments({ user: userId }),
        Clothing.countDocuments({ user: userId, wearCount: { $gt: 0 } }),
        Outfit.countDocuments({ user: userId }),
        Outfit.countDocuments({ user: userId, isSaved: true }),
      ]);

    if (!todaysPick) {
      todaysPick = await buildAiOutfitFromCloset(userId, req.user.styleTags);
      await todaysPick.populate('items');
      outfitsCount += 1;
    }

    const wornPercentage =
      itemsCount > 0 ? Math.round((wornItemsCount / itemsCount) * 100) : 0;

    return res.status(200).json({
      success: true,
      data: {
        greeting: getGreeting(req.user.fullName),
        weather: {
          temperatureC: Number(req.query.temp) || 18,
          condition: req.query.condition || 'Mild & Sunny',
          display: `${Number(req.query.temp) || 18}°C · ${req.query.condition || 'Mild & Sunny'}`,
        },
        user: {
          id: req.user._id,
          fullName: req.user.fullName,
          username: req.user.username,
          avatarUrl: req.user.avatarUrl,
        },
        todaysPick,
        closetPairings: pairings,
        wardrobeSnapshot: {
          items: itemsCount,
          outfits: outfitsCount,
          saved: savedCount,
          wornPercentage,
          wornDisplay: `${wornPercentage}%`,
        },
      },
    });
  } catch (error) {
    next(error);
  }
};

// GET /api/home/pairings
const getPairings = async (req, res, next) => {
  try {
    const pairings = await Pairing.find({ user: req.user._id })
      .populate('matchedItems')
      .sort('-createdAt');

    return res.status(200).json({
      success: true,
      data: {
        count: pairings.length,
        pairings,
      },
    });
  } catch (error) {
    next(error);
  }
};

// GET /api/home/pairings/:id
const getPairingById = async (req, res, next) => {
  try {
    const pairing = await Pairing.findOne({
      _id: req.params.id,
      user: req.user._id,
    }).populate('matchedItems');

    if (!pairing) {
      return res.status(404).json({
        success: false,
        message: 'Pairing not found.',
      });
    }

    return res.status(200).json({
      success: true,
      data: { pairing },
    });
  } catch (error) {
    next(error);
  }
};

// POST /api/home/pairings
const createPairing = async (req, res, next) => {
  try {
    const {
      title,
      subtitle,
      category,
      color,
      imageUrl,
      matchCount = 0,
      matchLabel = 'looks',
      matchedItems = [],
      styleTags = [],
    } = req.body;

    if (!title) {
      return res.status(400).json({
        success: false,
        message: 'Pairing title is required.',
      });
    }

    const pairing = await Pairing.create({
      user: req.user._id,
      title: String(title).trim(),
      subtitle: subtitle || `Matches ${matchCount} ${matchLabel}`,
      category: category || 'Tops',
      color: color || 'Neutral',
      imageUrl: imageUrl || '',
      matchCount,
      matchLabel,
      matchedItems,
      styleTags,
    });

    await pairing.populate('matchedItems');

    return res.status(201).json({
      success: true,
      message: 'Pairing created successfully.',
      data: { pairing },
    });
  } catch (error) {
    next(error);
  }
};

// PATCH /api/home/pairings/:id/save
const toggleSavePairing = async (req, res, next) => {
  try {
    const pairing = await Pairing.findOne({
      _id: req.params.id,
      user: req.user._id,
    });

    if (!pairing) {
      return res.status(404).json({
        success: false,
        message: 'Pairing not found.',
      });
    }

    pairing.isSaved = !pairing.isSaved;
    await pairing.save();

    return res.status(200).json({
      success: true,
      message: pairing.isSaved ? 'Pairing saved.' : 'Pairing unsaved.',
      data: { pairing },
    });
  } catch (error) {
    next(error);
  }
};

module.exports = {
  getHomeDashboard,
  getPairings,
  getPairingById,
  createPairing,
  toggleSavePairing,
};
