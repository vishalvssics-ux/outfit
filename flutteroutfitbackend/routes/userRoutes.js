const express = require('express');
const {
  getProfile,
  updateProfile,
  uploadProfilePhoto,
  updatePreferences,
  changePassword,
} = require('../controllers/userController');
const { protect } = require('../middleware/auth');
const { uploadAvatar } = require('../middleware/upload');

const router = express.Router();

router.use(protect);

router.get('/profile', getProfile);
router.put('/profile', updateProfile);
router.post('/profile/photo', uploadAvatar.single('photo'), uploadProfilePhoto);
router.patch('/preferences', updatePreferences);
router.put('/change-password', changePassword);

module.exports = router;
