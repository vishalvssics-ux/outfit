const mongoose = require('mongoose');

const outfitSchema = new mongoose.Schema(
  {
    user: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
      index: true,
    },
    title: {
      type: String,
      required: [true, 'Outfit title is required'],
      trim: true,
      maxlength: [120, 'Outfit title cannot exceed 120 characters'],
    },
    subtitle: {
      type: String,
      default: '',
      trim: true,
    },
    description: {
      type: String,
      default: '',
      trim: true,
    },
    occasion: {
      type: String,
      default: 'Studio casual',
      trim: true,
    },
    items: [
      {
        type: mongoose.Schema.Types.ObjectId,
        ref: 'Clothing',
      },
    ],
    itemTags: {
      type: [String],
      default: [],
    },
    imageUrl: {
      type: String,
      default: '',
    },
    matchScore: {
      type: Number,
      default: 95,
      min: 0,
      max: 100,
    },
    styleTheme: {
      type: String,
      default: 'Earth Tones',
      trim: true,
    },
    isAiPick: {
      type: Boolean,
      default: false,
      index: true,
    },
    isSaved: {
      type: Boolean,
      default: false,
      index: true,
    },
    isWorn: {
      type: Boolean,
      default: false,
    },
    wearCount: {
      type: Number,
      default: 0,
      min: 0,
    },
    lastWornAt: {
      type: Date,
      default: null,
    },
    sourceScan: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'OutfitScan',
      default: null,
    },
  },
  {
    timestamps: true,
  }
);

outfitSchema.index({ user: 1, isAiPick: 1, createdAt: -1 });
outfitSchema.index({ user: 1, isSaved: 1 });

module.exports = mongoose.model('Outfit', outfitSchema);
