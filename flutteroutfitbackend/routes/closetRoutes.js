const express = require('express');
const {
  getClothes,
  getClothingById,
  addClothing,
  updateClothing,
  toggleFavorite,
  recordWear,
  deleteClothing,
} = require('../controllers/closetController');
const { protect } = require('../middleware/auth');
const { uploadClothing } = require('../middleware/upload');

const router = express.Router();

router.use(protect);

router.get('/', getClothes);
router.post('/', uploadClothing.single('image'), addClothing);
router.get('/:id', getClothingById);
router.put('/:id', uploadClothing.single('image'), updateClothing);
router.patch('/:id/favorite', toggleFavorite);
router.patch('/:id/wear', recordWear);
router.delete('/:id', deleteClothing);

module.exports = router;
