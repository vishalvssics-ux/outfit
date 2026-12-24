const express = require('express');
const {
  createScan,
  getScanHistory,
  getScanById,
  saveScanPiecesToCloset,
  generatePairingsForScan,
  deleteScan,
} = require('../controllers/scanController');
const { protect } = require('../middleware/auth');
const { uploadScan } = require('../middleware/upload');

const router = express.Router();

router.use(protect);

router.get('/', getScanHistory);
router.post('/', uploadScan.single('image'), createScan);
router.get('/:id', getScanById);
router.post('/:id/save-to-closet', saveScanPiecesToCloset);
router.post('/:id/pairings', generatePairingsForScan);
router.delete('/:id', deleteScan);

module.exports = router;
