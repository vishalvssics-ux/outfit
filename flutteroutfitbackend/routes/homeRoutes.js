const express = require('express');
const {
  getHomeDashboard,
  getPairings,
  getPairingById,
  createPairing,
  toggleSavePairing,
} = require('../controllers/homeController');
const { protect } = require('../middleware/auth');

const router = express.Router();

router.use(protect);

router.get('/', getHomeDashboard);
router.get('/pairings', getPairings);
router.post('/pairings', createPairing);
router.get('/pairings/:id', getPairingById);
router.patch('/pairings/:id/save', toggleSavePairing);

module.exports = router;
