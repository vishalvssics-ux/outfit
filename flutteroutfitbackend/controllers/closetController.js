const Clothing = require('../models/Clothing');

// GET /api/closet
const getClothes = async (req, res, next) => {
  try {
    const { category, search, favorite, sort = '-createdAt' } = req.query;
    const filter = { user: req.user._id };

    if (category && category !== 'All') {
      filter.category = category;
    }

    if (favorite === 'true' || favorite === 'false') {
      filter.favorite = favorite === 'true';
    }

    if (search && String(search).trim()) {
      const regex = new RegExp(String(search).trim(), 'i');
      filter.$or = [{ name: regex }, { color: regex }, { brand: regex }];
    }

    const [items, totalCount, categoryAggregation] = await Promise.all([
      Clothing.find(filter).sort(sort),
      Clothing.countDocuments({ user: req.user._id }),
      Clothing.aggregate([
        { $match: { user: req.user._id } },
        { $group: { _id: '$category', count: { $sum: 1 } } },
      ]),
    ]);

    const categoryCounts = { All: totalCount };
    for (const cat of Clothing.CATEGORIES) {
      categoryCounts[cat] = 0;
    }
    for (const entry of categoryAggregation) {
      categoryCounts[entry._id] = entry.count;
    }

    return res.status(200).json({
      success: true,
      data: {
        totalCount,
        filteredCount: items.length,
        categories: ['All', ...Clothing.CATEGORIES],
        categoryCounts,
        items,
      },
    });
  } catch (error) {
    next(error);
  }
};

// GET /api/closet/:id
const getClothingById = async (req, res, next) => {
  try {
    const item = await Clothing.findOne({
      _id: req.params.id,
      user: req.user._id,
    });

    if (!item) {
      return res.status(404).json({
        success: false,
        message: 'Clothing item not found.',
      });
    }

    return res.status(200).json({
      success: true,
      data: { item },
    });
  } catch (error) {
    next(error);
  }
};

// POST /api/closet
const addClothing = async (req, res, next) => {
  try {
    const { name, category, color, favorite, brand, season, tags, imageUrl } = req.body;

    if (!name || !category || !color) {
      return res.status(400).json({
        success: false,
        message: 'Name, category, and color are required.',
      });
    }

    const resolvedImageUrl = req.file
      ? `/uploads/closet/${req.file.filename}`
      : imageUrl || '';

    const parsedTags = Array.isArray(tags)
      ? tags
      : typeof tags === 'string' && tags.trim()
        ? tags.split(',').map((t) => t.trim()).filter(Boolean)
        : [];

    const item = await Clothing.create({
      user: req.user._id,
      name: String(name).trim(),
      category: String(category).trim(),
      color: String(color).trim(),
      favorite: favorite === true || favorite === 'true',
      brand: brand ? String(brand).trim() : '',
      season: season || 'All Season',
      tags: parsedTags,
      imageUrl: resolvedImageUrl,
    });

    return res.status(201).json({
      success: true,
      message: 'Clothes added successfully.',
      data: { item },
    });
  } catch (error) {
    next(error);
  }
};

// PUT /api/closet/:id
const updateClothing = async (req, res, next) => {
  try {
    const item = await Clothing.findOne({
      _id: req.params.id,
      user: req.user._id,
    });

    if (!item) {
      return res.status(404).json({
        success: false,
        message: 'Clothing item not found.',
      });
    }

    const { name, category, color, favorite, brand, season, tags, imageUrl } = req.body;

    if (name !== undefined) item.name = String(name).trim();
    if (category !== undefined) item.category = String(category).trim();
    if (color !== undefined) item.color = String(color).trim();
    if (favorite !== undefined) {
      item.favorite = favorite === true || favorite === 'true';
    }
    if (brand !== undefined) item.brand = String(brand).trim();
    if (season !== undefined) item.season = season;
    if (Array.isArray(tags)) item.tags = tags;

    if (req.file) {
      item.imageUrl = `/uploads/closet/${req.file.filename}`;
    } else if (imageUrl !== undefined) {
      item.imageUrl = String(imageUrl).trim();
    }

    await item.save();

    return res.status(200).json({
      success: true,
      message: 'Clothes updated successfully.',
      data: { item },
    });
  } catch (error) {
    next(error);
  }
};

// PATCH /api/closet/:id/favorite
const toggleFavorite = async (req, res, next) => {
  try {
    const item = await Clothing.findOne({
      _id: req.params.id,
      user: req.user._id,
    });

    if (!item) {
      return res.status(404).json({
        success: false,
        message: 'Clothing item not found.',
      });
    }

    item.favorite = !item.favorite;
    await item.save();

    return res.status(200).json({
      success: true,
      message: item.favorite
        ? 'Added to favorites.'
        : 'Removed from favorites.',
      data: { item },
    });
  } catch (error) {
    next(error);
  }
};

// PATCH /api/closet/:id/wear
const recordWear = async (req, res, next) => {
  try {
    const item = await Clothing.findOne({
      _id: req.params.id,
      user: req.user._id,
    });

    if (!item) {
      return res.status(404).json({
        success: false,
        message: 'Clothing item not found.',
      });
    }

    item.wearCount += 1;
    item.lastWornAt = new Date();
    await item.save();

    return res.status(200).json({
      success: true,
      message: 'Wear recorded.',
      data: { item },
    });
  } catch (error) {
    next(error);
  }
};

// DELETE /api/closet/:id
const deleteClothing = async (req, res, next) => {
  try {
    const item = await Clothing.findOneAndDelete({
      _id: req.params.id,
      user: req.user._id,
    });

    if (!item) {
      return res.status(404).json({
        success: false,
        message: 'Clothing item not found.',
      });
    }

    return res.status(200).json({
      success: true,
      message: 'Clothes deleted.',
      data: { deletedId: item._id },
    });
  } catch (error) {
    next(error);
  }
};

module.exports = {
  getClothes,
  getClothingById,
  addClothing,
  updateClothing,
  toggleFavorite,
  recordWear,
  deleteClothing,
};
