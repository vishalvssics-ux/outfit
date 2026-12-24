require('dotenv').config();
const mongoose = require('mongoose');
const connectDB = require('./config/db');
const User = require('./models/User');
const Clothing = require('./models/Clothing');
const Outfit = require('./models/Outfit');
const OutfitScan = require('./models/OutfitScan');
const Pairing = require('./models/Pairing');
const Notification = require('./models/Notification');

const seedData = async () => {
  try {
    await connectDB();

    const demoEmail = 'maya@looma.style';
    let user = await User.findOne({ email: demoEmail });

    if (user) {
      await Promise.all([
        Clothing.deleteMany({ user: user._id }),
        Outfit.deleteMany({ user: user._id }),
        OutfitScan.deleteMany({ user: user._id }),
        Pairing.deleteMany({ user: user._id }),
        Notification.deleteMany({ user: user._id }),
      ]);
      await User.deleteOne({ _id: user._id });
    }

    user = await User.create({
      fullName: 'Maya Lin',
      username: '@mayalin',
      email: demoEmail,
      password: 'Password123',
      bio: 'Curating effortless sage, linen, and earth-tone looks.',
      styleTitle: 'Everyday Minimalist',
      styleTags: ['Minimal', 'Earth Tones'],
      dailyOutfitAlerts: true,
      agreedToTerms: true,
      authProvider: 'local',
    });

    const clothes = await Clothing.insertMany([
      {
        user: user._id,
        name: 'White Casual Shirt',
        category: 'Tops',
        color: 'White',
        favorite: true,
        wearCount: 5,
        lastWornAt: new Date(),
      },
      {
        user: user._id,
        name: 'Green Jacket',
        category: 'Outerwear',
        color: 'Green',
        favorite: true,
        wearCount: 4,
        lastWornAt: new Date(),
      },
      {
        user: user._id,
        name: 'Blue Jeans',
        category: 'Bottoms',
        color: 'Blue',
        favorite: false,
        wearCount: 6,
        lastWornAt: new Date(),
      },
      {
        user: user._id,
        name: 'Black Dress',
        category: 'Dresses',
        color: 'Black',
        favorite: true,
        wearCount: 2,
        lastWornAt: new Date(),
      },
      {
        user: user._id,
        name: 'Brown Shoes',
        category: 'Footwear',
        color: 'Brown',
        favorite: false,
        wearCount: 7,
        lastWornAt: new Date(),
      },
      {
        user: user._id,
        name: 'Pink Top',
        category: 'Tops',
        color: 'Pink',
        favorite: false,
        wearCount: 0,
      },
    ]);

    await Outfit.create([
      {
        user: user._id,
        title: 'Sage Linen Studio',
        subtitle: '3 items from your closet · Studio casual',
        description: 'Sage blazer, white tee, cream trousers, tan loafers & watch',
        occasion: 'Studio casual',
        items: [clothes[1]._id, clothes[0]._id, clothes[4]._id],
        itemTags: ['Sage Blazer', 'Cream Trouser', 'Tan Loafer'],
        matchScore: 96,
        styleTheme: 'Earth Tones',
        isAiPick: true,
        isSaved: false,
        isWorn: true,
        wearCount: 2,
      },
      {
        user: user._id,
        title: 'Weekend Denim Ease',
        subtitle: '3 items from your closet · Everyday casual',
        description: 'White Casual Shirt, Blue Jeans, Brown Shoes',
        occasion: 'Everyday casual',
        items: [clothes[0]._id, clothes[2]._id, clothes[4]._id],
        itemTags: ['White Casual Shirt', 'Blue Jeans', 'Brown Shoes'],
        matchScore: 92,
        styleTheme: 'Minimal',
        isAiPick: false,
        isSaved: true,
        isWorn: true,
        wearCount: 3,
      },
    ]);

    await Pairing.insertMany([
      {
        user: user._id,
        title: 'Terracotta Knit Polo',
        subtitle: 'Matches 8 bottoms',
        category: 'Tops',
        color: 'Terracotta',
        matchCount: 8,
        matchLabel: 'bottoms',
        matchedItems: [clothes[2]._id],
        styleTags: ['Earth Tones', 'Smart Casual'],
      },
      {
        user: user._id,
        title: 'Olive Trench Coat',
        subtitle: 'Matches 11 looks',
        category: 'Outerwear',
        color: 'Olive',
        matchCount: 11,
        matchLabel: 'looks',
        matchedItems: [clothes[0]._id, clothes[2]._id, clothes[3]._id],
        styleTags: ['Minimal', 'Earth Tones'],
      },
    ]);

    await OutfitScan.create({
      user: user._id,
      mode: 'full_outfit',
      flashUsed: false,
      stylePalette: 'Earth Tones',
      detectedPieces: [
        { name: 'Olive Trench Coat', category: 'Outerwear', color: 'Olive', confidence: 98 },
        { name: 'Cream Ribbed Knit', category: 'Tops', color: 'Cream', confidence: 95 },
        { name: 'Stone Trouser', category: 'Bottoms', color: 'Stone', confidence: 93 },
      ],
    });

    await Notification.insertMany([
      {
        user: user._id,
        title: "Today's AI outfit pick is ready",
        message: 'Sage Linen Studio is a 96% match for today’s 18°C mild & sunny weather.',
        type: 'outfit_alert',
      },
      {
        user: user._id,
        title: 'Outfit scan saved',
        message: '3 garments detected in your recent Earth Tones scan.',
        type: 'scan_result',
      },
    ]);

    console.log('Seed complete! Demo login -> email: maya@looma.style | password: Password123');
    await mongoose.connection.close();
    process.exit(0);
  } catch (error) {
    console.error('Seed failed:', error);
    await mongoose.connection.close();
    process.exit(1);
  }
};

seedData();
