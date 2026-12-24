const express = require('express');
const {
  getOutfits,
  getTodaysPick,
  getOutfitById,
  createOutfit,
  updateOutfit,
  toggleSaveOutfit,
  recordOutfitWear,
  deleteOutfit,
} = require('../controllers/outfitController');
const { protect } = require('../middleware/auth');

const router = express.Router();

router.use(protect);

router.get('/', getOutfits);
router.get('/today', getTodaysPick);
router.post('/', createOutfit);
router.get('/:id', getOutfitById);
router.put('/:id', updateOutfit);
router.patch('/:id/save', toggleSaveOutfit);
router.patch('/:id/wear', recordOutfitWear);
router.delete('/:id', deleteOutfit);

module.exports = router;
