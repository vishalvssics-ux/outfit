const mongoose = require('mongoose');

const pairingSchema = new mongoose.Schema(
  {
    user: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
      index: true,
    },
    title: {
      type: String,
      required: [true, 'Pairing title is required'],
      trim: true,
    },
    subtitle: {
      type: String,
      default: '',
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
    imageUrl: {
      type: String,
      default: '',
    },
    matchCount: {
      type: Number,
      default: 0,
      min: 0,
    },
    matchLabel: {
      type: String,
      default: 'looks',
      trim: true,
    },
    matchedItems: [
      {
        type: mongoose.Schema.Types.ObjectId,
        ref: 'Clothing',
      },
    ],
    styleTags: {
      type: [String],
      default: [],
    },
    isSaved: {
      type: Boolean,
      default: false,
    },
  },
  {
    timestamps: true,
  }
);

pairingSchema.index({ user: 1, createdAt: -1 });

module.exports = mongoose.model('Pairing', pairingSchema);
