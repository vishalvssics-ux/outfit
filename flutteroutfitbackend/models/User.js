const mongoose = require('mongoose');
const bcrypt = require('bcryptjs');

const ALLOWED_STYLE_TAGS = [
  'Minimal',
  'Earth Tones',
  'Smart Casual',
  'Capsule',
  'Streetwear',
  'Classic',
  'Bohemian',
  'Athleisure',
];

const userSchema = new mongoose.Schema(
  {
    fullName: {
      type: String,
      required: [true, 'Full name is required'],
      trim: true,
      maxlength: [80, 'Full name cannot exceed 80 characters'],
    },
    username: {
      type: String,
      required: [true, 'Username is required'],
      unique: true,
      trim: true,
      lowercase: true,
    },
    email: {
      type: String,
      required: [true, 'Email address is required'],
      unique: true,
      trim: true,
      lowercase: true,
      match: [/^[^@]+@[^@]+\.[^@]+$/, 'Please provide a valid email address'],
    },
    password: {
      type: String,
      required: function () {
        return this.authProvider === 'local';
      },
      minlength: [8, 'Password must be at least 8 characters long'],
      select: false,
    },
    bio: {
      type: String,
      default: 'Curating effortless sage, linen, and earth-tone looks.',
      trim: true,
      maxlength: [250, 'Bio cannot exceed 250 characters'],
    },
    styleTitle: {
      type: String,
      default: 'Everyday Minimalist',
      trim: true,
    },
    avatarUrl: {
      type: String,
      default: '',
    },
    styleTags: {
      type: [String],
      default: ['Minimal', 'Earth Tones'],
    },
    dailyOutfitAlerts: {
      type: Boolean,
      default: true,
    },
    agreedToTerms: {
      type: Boolean,
      default: true,
    },
    authProvider: {
      type: String,
      enum: ['local', 'google', 'apple'],
      default: 'local',
    },
    providerId: {
      type: String,
      default: null,
    },
    lastLoginAt: {
      type: Date,
      default: Date.now,
    },
  },
  {
    timestamps: true,
  }
);

userSchema.pre('save', async function (next) {
  if (!this.isModified('password') || !this.password) {
    return next();
  }
  const salt = await bcrypt.genSalt(10);
  this.password = await bcrypt.hash(this.password, salt);
  next();
});

userSchema.methods.comparePassword = async function (candidatePassword) {
  if (!this.password) return false;
  return bcrypt.compare(candidatePassword, this.password);
};

userSchema.methods.toSafeObject = function () {
  const obj = this.toObject();
  delete obj.password;
  delete obj.__v;
  return obj;
};

userSchema.statics.ALLOWED_STYLE_TAGS = ALLOWED_STYLE_TAGS;

module.exports = mongoose.model('User', userSchema);
