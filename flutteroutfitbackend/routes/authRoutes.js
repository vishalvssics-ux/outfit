const express = require('express');
const {
  register,
  login,
  socialAuth,
  forgotPassword,
  resendOtp,
  verifyOtp,
  resetPassword,
  logout,
} = require('../controllers/authController');
const { protect } = require('../middleware/auth');

const router = express.Router();

router.post('/register', register);
router.post('/login', login);
router.post('/social', socialAuth);
router.post('/forgot-password', forgotPassword);
router.post('/resend-otp', resendOtp);
router.post('/verify-otp', verifyOtp);
router.post('/reset-password', resetPassword);
router.post('/logout', protect, logout);

module.exports = router;
