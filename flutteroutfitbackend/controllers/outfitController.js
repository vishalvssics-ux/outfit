const Outfit = require('../models/Outfit');
const Clothing = require('../models/Clothing');

const buildAiOutfitFromCloset = async (userId, styleTags = ['Earth Tones']) => {
  const clothes = await Clothing.find({ user: userId }).sort('-favorite -createdAt');

  const top = clothes.find((c) => c.category === 'Tops' || c.category === 'Dresses');
  const bottom = clothes.find((c) => c.category === 'Bottoms');
  const outerwear = clothes.find((c) => c.category === 'Outerwear');
  const footwear = clothes.find((c) => c.category === 'Footwear');

  const selected = [outerwear, top, bottom, footwear].filter(Boolean).slice(0, 3);

  if (selected.length === 0) {
    return Outfit.create({
      user: userId,
      title: 'Sage Linen Studio',
      subtitle: '3 items from your closet · Studio casual',
      description: 'Sage blazer, white tee, cream trousers, tan loafers & watch',
      occasion: 'Studio casual',
      items: [],
      itemTags: ['Sage Blazer', 'Cream Trouser', 'Tan Loafer'],
      matchScore: 96,
      styleTheme: styleTags[0] || 'Earth Tones',
      isAiPick: true,
      isSaved: false,
    });
  }

  const itemTags = selected.map((c) => c.name);
  const title = `${selected[0].color} ${styleTags[0] || 'Studio'} Look`;

  return Outfit.create({
    user: userId,
    title,
    subtitle: `${selected.length} items from your closet · Studio casual`,
    description: itemTags.join(', '),
    occasion: 'Studio casual',
    items: selected.map((c) => c._id),
    itemTags,
    matchScore: 96,
    styleTheme: styleTags[0] || 'Earth Tones',
    isAiPick: true,
    isSaved: false,
  });
};

// GET /api/outfits
const getOutfits = async (req, res, next) => {
  try {
    const { saved, aiPick, occasion } = req.query;
    const filter = { user: req.user._id };

    if (saved === 'true' || saved === 'false') {
      filter.isSaved = saved === 'true';
    }
    if (aiPick === 'true' || aiPick === 'false') {
      filter.isAiPick = aiPick === 'true';
    }
    if (occasion) {
      filter.occasion = new RegExp(String(occasion).trim(), 'i');
    }

    const outfits = await Outfit.find(filter)
      .populate('items')
      .sort('-createdAt');

    return res.status(200).json({
      success: true,
      data: {
        count: outfits.length,
        outfits,
      },
    });
  } catch (error) {
    next(error);
  }
};

// GET /api/outfits/today
const getTodaysPick = async (req, res, next) => {
  try {
    let pick = await Outfit.findOne({
      user: req.user._id,
      isAiPick: true,
    })
      .populate('items')
      .sort('-createdAt');

    if (!pick) {
      pick = await buildAiOutfitFromCloset(req.user._id, req.user.styleTags);
      await pick.populate('items');
    }

    return res.status(200).json({
      success: true,
      data: { outfit: pick },
    });
  } catch (error) {
    next(error);
  }
};

// GET /api/outfits/:id
const getOutfitById = async (req, res, next) => {
  try {
    const outfit = await Outfit.findOne({
      _id: req.params.id,
      user: req.user._id,
    }).populate('items');

    if (!outfit) {
      return res.status(404).json({
        success: false,
        message: 'Outfit not found.',
      });
    }

    return res.status(200).json({
      success: true,
      data: { outfit },
    });
  } catch (error) {
    next(error);
  }
};

// POST /api/outfits
const createOutfit = async (req, res, next) => {
  try {
    const {
      title,
      subtitle,
      description,
      occasion,
      items = [],
      itemTags = [],
      imageUrl,
      matchScore,
      styleTheme,
      isAiPick,
      isSaved,
    } = req.body;

    if (!title) {
      return res.status(400).json({
        success: false,
        message: 'Outfit title is required.',
      });
    }

    let resolvedTags = Array.isArray(itemTags) ? itemTags : [];
    if (resolvedTags.length === 0 && Array.isArray(items) && items.length > 0) {
      const clothes = await Clothing.find({
        _id: { $in: items },
        user: req.user._id,
      });
      resolvedTags = clothes.map((c) => c.name);
    }

    const outfit = await Outfit.create({
      user: req.user._id,
      title: String(title).trim(),
      subtitle:
        subtitle ||
        `${resolvedTags.length || items.length} items from your closet · ${occasion || 'Studio casual'}`,
      description: description || resolvedTags.join(', '),
      occasion: occasion || 'Studio casual',
      items,
      itemTags: resolvedTags,
      imageUrl: imageUrl || '',
      matchScore: matchScore ?? 94,
      styleTheme: styleTheme || 'Earth Tones',
      isAiPick: Boolean(isAiPick),
      isSaved: Boolean(isSaved),
    });

    await outfit.populate('items');

    return res.status(201).json({
      success: true,
      message: 'Outfit created successfully.',
      data: { outfit },
    });
  } catch (error) {
    next(error);
  }
};

// PUT /api/outfits/:id
const updateOutfit = async (req, res, next) => {
  try {
    const outfit = await Outfit.findOne({
      _id: req.params.id,
      user: req.user._id,
    });

    if (!outfit) {
      return res.status(404).json({
        success: false,
        message: 'Outfit not found.',
      });
    }

    const allowedFields = [
      'title',
      'subtitle',
      'description',
      'occasion',
      'items',
      'itemTags',
      'imageUrl',
      'matchScore',
      'styleTheme',
      'isAiPick',
      'isSaved',
    ];

    for (const field of allowedFields) {
      if (req.body[field] !== undefined) {
        outfit[field] = req.body[field];
      }
    }

    await outfit.save();
    await outfit.populate('items');

    return res.status(200).json({
      success: true,
      message: 'Outfit updated successfully.',
      data: { outfit },
    });
  } catch (error) {
    next(error);
  }
};

// PATCH /api/outfits/:id/save
const toggleSaveOutfit = async (req, res, next) => {
  try {
    const outfit = await Outfit.findOne({
      _id: req.params.id,
      user: req.user._id,
    });

    if (!outfit) {
      return res.status(404).json({
        success: false,
        message: 'Outfit not found.',
      });
    }

    outfit.isSaved = !outfit.isSaved;
    await outfit.save();

    return res.status(200).json({
      success: true,
      message: outfit.isSaved
        ? 'Outfit saved successfully.'
        : 'Outfit removed from saved.',
      data: { outfit },
    });
  } catch (error) {
    next(error);
  }
};

// PATCH /api/outfits/:id/wear
const recordOutfitWear = async (req, res, next) => {
  try {
    const outfit = await Outfit.findOne({
      _id: req.params.id,
      user: req.user._id,
    });

    if (!outfit) {
      return res.status(404).json({
        success: false,
        message: 'Outfit not found.',
      });
    }

    outfit.isWorn = true;
    outfit.wearCount += 1;
    outfit.lastWornAt = new Date();
    await outfit.save();

    if (outfit.items.length > 0) {
      await Clothing.updateMany(
        { _id: { $in: outfit.items }, user: req.user._id },
        { $inc: { wearCount: 1 }, $set: { lastWornAt: new Date() } }
      );
    }

    return res.status(200).json({
      success: true,
      message: 'Outfit wear logged.',
      data: { outfit },
    });
  } catch (error) {
    next(error);
  }
};

// DELETE /api/outfits/:id
const deleteOutfit = async (req, res, next) => {
  try {
    const outfit = await Outfit.findOneAndDelete({
      _id: req.params.id,
      user: req.user._id,
    });

    if (!outfit) {
      return res.status(404).json({
        success: false,
        message: 'Outfit not found.',
      });
    }

    return res.status(200).json({
      success: true,
      message: 'Outfit deleted.',
      data: { deletedId: outfit._id },
    });
  } catch (error) {
    next(error);
  }
};

module.exports = {
  buildAiOutfitFromCloset,
  getOutfits,
  getTodaysPick,
  getOutfitById,
  createOutfit,
  updateOutfit,
  toggleSaveOutfit,
  recordOutfitWear,
  deleteOutfit,
};
