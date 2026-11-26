import { Router } from 'express';
import { auth } from '../../middleware/auth.js';
import { validate } from '../../middleware/validate.js';
import { handleAvatarUpload } from '../../middleware/upload.js';
import { updateProfileSchema, changePasswordSchema } from './schema.js';
import { updateProfile, updateProfilePhoto, changePassword } from './controller.js';

const router = Router();

// Semua route profil butuh login
router.use(auth);

// PUT /api/profile
router.put('/', validate(updateProfileSchema), updateProfile);

// POST /api/profile/photo
router.post('/photo', handleAvatarUpload, updateProfilePhoto);

// PUT /api/profile/password
router.put('/password', validate(changePasswordSchema), changePassword);

export default router;
