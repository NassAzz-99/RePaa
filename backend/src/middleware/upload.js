import multer from 'multer';
import path from 'path';
import { fileURLToPath } from 'url';
import fs from 'fs';

const __dirname = path.dirname(fileURLToPath(import.meta.url));

// Pastikan folder uploads/vehicles dan uploads/avatars ada
const UPLOAD_DIR = path.join(__dirname, '..', '..', 'uploads', 'vehicles');
const AVATAR_DIR = path.join(__dirname, '..', '..', 'uploads', 'avatars');
fs.mkdirSync(UPLOAD_DIR, { recursive: true });
fs.mkdirSync(AVATAR_DIR, { recursive: true });

function makeStorage(dir) {
  return multer.diskStorage({
    destination(_req, _file, cb) {
      cb(null, dir);
    },
    filename(_req, file, cb) {
      const ext = path.extname(file.originalname).toLowerCase();
      const unique = `${Date.now()}-${Math.random().toString(36).slice(2, 8)}`;
      cb(null, `${unique}${ext}`);
    },
  });
}

function fileFilter(_req, file, cb) {
  const allowed = ['image/jpeg', 'image/png', 'image/webp'];
  if (allowed.includes(file.mimetype)) {
    cb(null, true);
  } else {
    cb(new Error('Format file tidak didukung. Hanya jpg, png, webp yang diizinkan.'));
  }
}

function wrapUpload(uploader) {
  return (req, res, next) => {
    uploader(req, res, (err) => {
      if (err instanceof multer.MulterError) {
        if (err.code === 'LIMIT_FILE_SIZE') {
          return res.status(422).json({
            success: false,
            message: 'Ukuran file terlalu besar. Maksimal 3 MB.',
          });
        }
        return res.status(422).json({ success: false, message: err.message });
      }
      if (err) {
        return res.status(422).json({ success: false, message: err.message });
      }
      next();
    });
  };
}

// Maks 3 MB sesuai blueprint
export const uploadVehiclePhoto = multer({
  storage: makeStorage(UPLOAD_DIR),
  fileFilter,
  limits: { fileSize: 3 * 1024 * 1024 },
}).single('photo');

export const uploadAvatarPhoto = multer({
  storage: makeStorage(AVATAR_DIR),
  fileFilter,
  limits: { fileSize: 3 * 1024 * 1024 },
}).single('photo');

/**
 * Wrapper agar multer error bisa diteruskan ke error handler Express.
 */
export const handleUpload = wrapUpload(uploadVehiclePhoto);
export const handleAvatarUpload = wrapUpload(uploadAvatarPhoto);
