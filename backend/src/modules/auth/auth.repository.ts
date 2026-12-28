import { db } from '../../config/db.js';

const where = (target: string) =>
  target.includes('@') ? { email: target } : { phone: target };

export const findByTarget = (target: string) =>
  db.user.findUnique({ where: where(target) });

export function saveUnverified(target: string, passwordHash: string, role: 'CUSTOMER' | 'CHEF') {
  const isChef = role === 'CHEF';
  return db.user.upsert({
    where: where(target),
    create: {
      ...where(target),
      passwordHash,
      role,
      chefProfile: isChef ? { create: {} } : undefined,
    },
    update: {
      passwordHash,
      role,
      chefProfile: isChef ? { upsert: { create: {}, update: {} } } : undefined,
    },
  });
}

export const replaceOtp = (target: string, codeHash: string) =>
  db.$transaction([
    db.otp.deleteMany({ where: { target } }),
    db.otp.create({
      data: { target, codeHash, expiresAt: new Date(Date.now() + 5 * 60_000) },
    }),
  ]);

export const latestOtp = (target: string) =>
  db.otp.findFirst({ where: { target }, orderBy: { createdAt: 'desc' } });

export const countAttempt = (id: string) =>
  db.otp.updateMany({
    where: { id, attempts: { lt: 5 } },
    data: { attempts: { increment: 1 } },
  });

export const deleteOtp = (id: string) => db.otp.deleteMany({ where: { id } });

export const markVerified = (target: string) =>
  db.user.update({ where: where(target), data: { phoneVerified: true } });

export const findForLogin = (target: string) =>
  db.user.findUnique({ where: where(target), include: { chefProfile: true } });

export const saveRefreshToken = (userId: string, tokenHash: string) =>
  db.refreshToken.create({
    data: { userId, tokenHash, expiresAt: new Date(Date.now() + 30 * 86_400_000) },
  });

export const findById = (id: string) =>
  db.user.findUnique({ where: { id }, include: { chefProfile: true } });

export const findRefreshToken = (tokenHash: string) =>
  db.refreshToken.findUnique({ where: { tokenHash } });

export const deleteRefreshToken = (tokenHash: string) =>
  db.refreshToken.deleteMany({ where: { tokenHash } });

export const resetPassword = (userId: string, passwordHash: string) =>
  db.$transaction([
    db.user.update({ where: { id: userId }, data: { passwordHash, phoneVerified: true } }),
    db.refreshToken.deleteMany({ where: { userId } }), // sab devices logout
  ]);

export const approveChef = (userId: string) =>
  db.chefProfile.update({ where: { userId }, data: { status: 'APPROVED' } });