const mongoose = require('mongoose');

const detectedPieceSchema = new mongoose.Schema(
  {
    name: {
      type: String,
      required: true,
      trim: true,
    },
    category: {
      type: String,
      enum: ['Tops', 'Bottoms', 'Dresses', 'Footwear', 'Outerwear'],
      default: 'Tops',
    },
    color: {
      type: String,
      default: 'Neutral',
      trim: true,
    },
    confidence: {
      type: Number,
      default: 95,
      min: 0,
      max: 100,
    },
    savedClothingId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Clothing',
      default: null,
    },
  },
  { _id: false }
);

const outfitScanSchema = new mongoose.Schema(
  {
    user: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
      index: true,
    },
    mode: {
      type: String,
      enum: ['full_outfit', 'single_item'],
      default: 'full_outfit',
    },
    imageUrl: {
      type: String,
      default: '',
    },
    flashUsed: {
      type: Boolean,
      default: false,
    },
    stylePalette: {
      type: String,
      default: 'Earth Tones',
      trim: true,
    },
    detectedPieces: {
      type: [detectedPieceSchema],
      default: [],
    },
    generatedOutfits: [
      {
        type: mongoose.Schema.Types.ObjectId,
        ref: 'Outfit',
      },
    ],
    notes: {
      type: String,
      default: '',
      trim: true,
    },
  },
  {
    timestamps: true,
  }
);

outfitScanSchema.index({ user: 1, createdAt: -1 });

module.exports = mongoose.model('OutfitScan', outfitScanSchema);
