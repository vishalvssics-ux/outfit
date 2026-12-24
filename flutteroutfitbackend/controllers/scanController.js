const OutfitScan = require('../models/OutfitScan');
const Clothing = require('../models/Clothing');
const Outfit = require('../models/Outfit');
const Notification = require('../models/Notification');

const DEFAULT_FULL_OUTFIT_DETECTION = [
  { name: 'Olive Trench Coat', category: 'Outerwear', color: 'Olive', confidence: 98 },
  { name: 'Cream Ribbed Knit', category: 'Tops', color: 'Cream', confidence: 95 },
  { name: 'Stone Trouser', category: 'Bottoms', color: 'Stone', confidence: 93 },
];

const DEFAULT_SINGLE_ITEM_DETECTION = [
  { name: 'Olive Trench Coat', category: 'Outerwear', color: 'Olive', confidence: 98 },
];

// POST /api/scans
const createScan = async (req, res, next) => {
  try {
    const { mode = 'full_outfit', flashUsed = false, imageUrl, stylePalette, notes } = req.body;
    let { detectedPieces } = req.body;

    if (!['full_outfit', 'single_item'].includes(mode)) {
      return res.status(400).json({
        success: false,
        message: 'Scan mode must be either "full_outfit" or "single_item".',
      });
    }

    if (typeof detectedPieces === 'string') {
      try {
        detectedPieces = JSON.parse(detectedPieces);
      } catch (_err) {
        detectedPieces = [];
      }
    }

    const pieces =
      Array.isArray(detectedPieces) && detectedPieces.length > 0
        ? detectedPieces
        : mode === 'single_item'
          ? DEFAULT_SINGLE_ITEM_DETECTION
          : DEFAULT_FULL_OUTFIT_DETECTION;

    const resolvedImageUrl = req.file
      ? `/uploads/scans/${req.file.filename}`
      : imageUrl || '';

    const scan = await OutfitScan.create({
      user: req.user._id,
      mode,
      imageUrl: resolvedImageUrl,
      flashUsed: flashUsed === true || flashUsed === 'true',
      stylePalette: stylePalette || (req.user.styleTags?.[0] || 'Earth Tones'),
      detectedPieces: pieces,
      notes: notes ? String(notes).trim() : '',
    });

    await Notification.create({
      user: req.user._id,
      title: 'Outfit scan complete',
      message: `${pieces.length} garment${pieces.length === 1 ? '' : 's'} detected and ready to style.`,
      type: 'scan_result',
      metadata: { scanId: scan._id },
    });

    return res.status(201).json({
      success: true,
      message: `${pieces.length} garments detected.`,
      data: { scan },
    });
  } catch (error) {
    next(error);
  }
};

// GET /api/scans
const getScanHistory = async (req, res, next) => {
  try {
    const { mode } = req.query;
    const filter = { user: req.user._id };

    if (mode && ['full_outfit', 'single_item'].includes(mode)) {
      filter.mode = mode;
    }

    const scans = await OutfitScan.find(filter)
      .populate('generatedOutfits')
      .sort('-createdAt');

    return res.status(200).json({
      success: true,
      data: {
        count: scans.length,
        scans,
      },
    });
  } catch (error) {
    next(error);
  }
};

// GET /api/scans/:id
const getScanById = async (req, res, next) => {
  try {
    const scan = await OutfitScan.findOne({
      _id: req.params.id,
      user: req.user._id,
    }).populate('generatedOutfits');

    if (!scan) {
      return res.status(404).json({
        success: false,
        message: 'Outfit scan not found.',
      });
    }

    return res.status(200).json({
      success: true,
      data: { scan },
    });
  } catch (error) {
    next(error);
  }
};

// POST /api/scans/:id/save-to-closet
const saveScanPiecesToCloset = async (req, res, next) => {
  try {
    const scan = await OutfitScan.findOne({
      _id: req.params.id,
      user: req.user._id,
    });

    if (!scan) {
      return res.status(404).json({
        success: false,
        message: 'Outfit scan not found.',
      });
    }

    const savedItems = [];

    for (const piece of scan.detectedPieces) {
      if (piece.savedClothingId) continue;

      const clothing = await Clothing.create({
        user: req.user._id,
        name: piece.name,
        category: piece.category || 'Tops',
        color: piece.color || 'Neutral',
        imageUrl: scan.imageUrl || '',
        tags: [scan.stylePalette],
      });

      piece.savedClothingId = clothing._id;
      savedItems.push(clothing);
    }

    await scan.save();

    return res.status(201).json({
      success: true,
      message: `${savedItems.length} detected item${savedItems.length === 1 ? '' : 's'} saved to your closet.`,
      data: {
        savedItems,
        scan,
      },
    });
  } catch (error) {
    next(error);
  }
};

// POST /api/scans/:id/pairings
const generatePairingsForScan = async (req, res, next) => {
  try {
    const scan = await OutfitScan.findOne({
      _id: req.params.id,
      user: req.user._id,
    });

    if (!scan) {
      return res.status(404).json({
        success: false,
        message: 'Outfit scan not found.',
      });
    }

    const closetItems = await Clothing.find({ user: req.user._id }).limit(10);
    const detectedNames = scan.detectedPieces.map((p) => p.name);

    const complementClothes = closetItems.slice(0, 2);
    const combinedTags = [
      ...detectedNames,
      ...complementClothes.map((c) => c.name),
    ].slice(0, 4);

    const generatedOutfit = await Outfit.create({
      user: req.user._id,
      title: `${scan.stylePalette} Styled Look`,
      subtitle: `${combinedTags.length} pieces paired · Smart Casual`,
      description: `Styled from your scan: ${combinedTags.join(', ')}`,
      occasion: 'Smart Casual',
      items: complementClothes.map((c) => c._id),
      itemTags: combinedTags,
      imageUrl: scan.imageUrl || '',
      matchScore: 95,
      styleTheme: scan.stylePalette,
      isAiPick: false,
      isSaved: false,
      sourceScan: scan._id,
    });

    scan.generatedOutfits.push(generatedOutfit._id);
    await scan.save();

    await generatedOutfit.populate('items');

    return res.status(201).json({
      success: true,
      message: 'Outfit pairings generated successfully.',
      data: {
        scanId: scan._id,
        pairings: [generatedOutfit],
      },
    });
  } catch (error) {
    next(error);
  }
};

// DELETE /api/scans/:id
const deleteScan = async (req, res, next) => {
  try {
    const scan = await OutfitScan.findOneAndDelete({
      _id: req.params.id,
      user: req.user._id,
    });

    if (!scan) {
      return res.status(404).json({
        success: false,
        message: 'Outfit scan not found.',
      });
    }

    return res.status(200).json({
      success: true,
      message: 'Scan deleted from history.',
      data: { deletedId: scan._id },
    });
  } catch (error) {
    next(error);
  }
};

module.exports = {
  createScan,
  getScanHistory,
  getScanById,
  saveScanPiecesToCloset,
  generatePairingsForScan,
  deleteScan,
};
