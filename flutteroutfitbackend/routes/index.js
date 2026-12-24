const express = require('express');
const authRoutes = require('./authRoutes');
const userRoutes = require('./userRoutes');
const closetRoutes = require('./closetRoutes');
const outfitRoutes = require('./outfitRoutes');
const scanRoutes = require('./scanRoutes');
const homeRoutes = require('./homeRoutes');
const notificationRoutes = require('./notificationRoutes');

const router = express.Router();

router.get('/health', (_req, res) => {
  res.status(200).json({
    success: true,
    service: 'flutteroutfitbackend (Looma API)',
    status: 'ok',
    timestamp: new Date().toISOString(),
  });
});

router.use('/auth', authRoutes);
router.use('/users', userRoutes);
router.use('/closet', closetRoutes);
router.use('/outfits', outfitRoutes);
router.use('/scans', scanRoutes);
router.use('/home', homeRoutes);
router.use('/notifications', notificationRoutes);

module.exports = router;
