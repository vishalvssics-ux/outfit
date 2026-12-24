const mongoose = require('mongoose');

const CLOTHING_CATEGORIES = [
  'Tops',
  'Bottoms',
  'Dresses',
  'Footwear',
  'Outerwear',
];

const clothingSchema = new mongoose.Schema(
  {
    user: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
      index: true,
    },
    name: {
      type: String,
      required: [true, 'Clothing name is required'],
      trim: true,
      maxlength: [100, 'Clothing name cannot exceed 100 characters'],
    },
    category: {
      type: String,
      required: [true, 'Category is required'],
      enum: {
        values: CLOTHING_CATEGORIES,
        message: 'Category must be one of: Tops, Bottoms, Dresses, Footwear, Outerwear',
      },
      index: true,
    },
    color: {
      type: String,
      required: [true, 'Color is required'],
      trim: true,
      maxlength: [50, 'Color cannot exceed 50 characters'],
    },
    favorite: {
      type: Boolean,
      default: false,
      index: true,
    },
    imageUrl: {
      type: String,
      default: '',
    },
    brand: {
      type: String,
      default: '',
      trim: true,
    },
    season: {
      type: String,
      enum: ['All Season', 'Spring', 'Summer', 'Autumn', 'Winter'],
      default: 'All Season',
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
    tags: {
      type: [String],
      default: [],
    },
  },
  {
    timestamps: true,
  }
);

clothingSchema.index({ user: 1, category: 1 });
clothingSchema.index({ name: 'text', color: 'text' });

clothingSchema.statics.CATEGORIES = CLOTHING_CATEGORIES;

module.exports = mongoose.model('Clothing', clothingSchema);
