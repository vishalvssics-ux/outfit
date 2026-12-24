const fs = require('fs');
const path = require('path');
const multer = require('multer');

const ensureDir = (dirPath) => {
  if (!fs.existsSync(dirPath)) {
    fs.mkdirSync(dirPath, { recursive: true });
  }
};

const createUploader = (subfolder) => {
  const uploadPath = path.join(__dirname, '..', 'uploads', subfolder);
  ensureDir(uploadPath);

  const storage = multer.diskStorage({
    destination: (_req, _file, cb) => {
      ensureDir(uploadPath);
      cb(null, uploadPath);
    },
    filename: (_req, file, cb) => {
      const ext = path.extname(file.originalname || '.jpg').toLowerCase() || '.jpg';
      const uniqueSuffix = `${Date.now()}-${Math.round(Math.random() * 1e9)}`;
      cb(null, `${subfolder}-${uniqueSuffix}${ext}`);
    },
  });

  const allowedExtensions = ['.jpg', '.jpeg', '.png', '.webp', '.gif', '.heic'];

  const fileFilter = (_req, file, cb) => {
    const ext = path.extname(file.originalname || '').toLowerCase();
    if (
      (file.mimetype && file.mimetype.startsWith('image/')) ||
      allowedExtensions.includes(ext)
    ) {
      cb(null, true);
    } else {
      cb(new Error('Only image files are allowed'), false);
    }
  };

  return multer({
    storage,
    fileFilter,
    limits: {
      fileSize: 5 * 1024 * 1024, // 5 MB
    },
  });
};

module.exports = {
  uploadAvatar: createUploader('avatars'),
  uploadClothing: createUploader('closet'),
  uploadScan: createUploader('scans'),
};
