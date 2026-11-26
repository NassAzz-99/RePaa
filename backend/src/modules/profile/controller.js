import bcrypt from 'bcryptjs';
import fs from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';
import prisma from '../../lib/prisma.js';
import { env } from '../../config/env.js';
import { buildPhotoUrl } from '../../lib/date.js';
import { sendSuccess, sendError } from '../../lib/response.js';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const BACKEND_ROOT = path.join(__dirname, '..', '..', '..');

function formatProfileUser(u) {
  return {
    id: u.id,
    name: u.name,
    email: u.email,
    role: u.role,
    photo_url: buildPhotoUrl(u.photo_path, env.PUBLIC_URL),
    is_active: u.is_active,
    updated_at: u.updated_at,
  };
}

/** PUT /api/profile */
export async function updateProfile(req, res, next) {
  try {
    const { name, email } = req.validated;
    const userId = req.user.id;

    // Cek email tidak dipakai user lain
    if (email !== req.user.email) {
      const existing = await prisma.user.findFirst({
        where: { email, NOT: { id: userId } },
      });
      if (existing) {
        return sendError(res, {
          message: 'Data tidak valid.',
          errors: { email: ['Email sudah digunakan akun lain.'] },
          status: 422,
        });
      }
    }

    const updated = await prisma.user.update({
      where: { id: userId },
      data: { name, email },
      select: { id: true, name: true, email: true, role: true, photo_path: true, is_active: true, updated_at: true },
    });

    return sendSuccess(res, {
      message: 'Profil berhasil diperbarui.',
      data: formatProfileUser(updated),
    });
  } catch (err) {
    next(err);
  }
}

/** POST /api/profile/photo */
export async function updateProfilePhoto(req, res, next) {
  try {
    if (!req.file) {
      return sendError(res, {
        message: 'File foto tidak ditemukan.',
        status: 422,
      });
    }

    const userId = req.user.id;
    const newPath = `uploads/avatars/${req.file.filename}`;

    // Hapus file foto lama jika ada
    if (req.user.photo_path) {
      const oldAbs = path.join(BACKEND_ROOT, req.user.photo_path);
      if (fs.existsSync(oldAbs)) {
        fs.unlink(oldAbs, () => {});
      }
    }

    const updated = await prisma.user.update({
      where: { id: userId },
      data: { photo_path: newPath },
      select: { id: true, name: true, email: true, role: true, photo_path: true, is_active: true, updated_at: true },
    });

    return sendSuccess(res, {
      message: 'Foto profil berhasil diperbarui.',
      data: formatProfileUser(updated),
    });
  } catch (err) {
    next(err);
  }
}

/** PUT /api/profile/password */
export async function changePassword(req, res, next) {
  try {
    const { current_password, password } = req.validated;
    const userId = req.user.id;

    const user = await prisma.user.findUnique({ where: { id: userId } });
    const match = await bcrypt.compare(current_password, user.password);
    if (!match) {
      return sendError(res, {
        message: 'Data tidak valid.',
        errors: { current_password: ['Password saat ini salah.'] },
        status: 422,
      });
    }

    const hashed = await bcrypt.hash(password, 12);
    await prisma.user.update({ where: { id: userId }, data: { password: hashed } });

    return sendSuccess(res, { message: 'Password berhasil diubah.' });
  } catch (err) {
    next(err);
  }
}
