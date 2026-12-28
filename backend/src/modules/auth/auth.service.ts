import { createHash, randomBytes, randomInt } from 'node:crypto';
import bcrypt from 'bcryptjs';
import jwt from 'jsonwebtoken';
import { sendEmailOtp } from '../../config/email.js';
import { sendSms } from '../../config/sms.js';
import { AppError } from '../../middleware/error.js';
import * as repo from './auth.repository.js';

type User = NonNullable<Awaited<ReturnType<typeof repo.findById>>>;

const sha256 = (value: string) => createHash('sha256').update(value).digest('hex');

async function sendOtp(target: string) {
  const last = await repo.latestOtp(target);
  const tooSoon = last && Date.now() - last.createdAt.getTime() < 60_000;
  if (process.env.NODE_ENV === 'production' && tooSoon) {
    throw new AppError(429, 'Please wait 1 minute before trying again.');
  }

  const code = String(randomInt(100000, 1000000));
  await repo.replaceOtp(target, sha256(target + code));

  if (target.includes('@')) await sendEmailOtp(target, code);
  else await sendSms(target, code);
}

function checkChefApproved(user: User) {
  if (user.role === 'CHEF' && user.chefProfile?.status !== 'APPROVED') {
    throw new AppError(403, 'Your chef account is not approved.');
  }
}

async function createTokens(userId: string) {
  const accessToken = jwt.sign({ sub: userId }, process.env.JWT_SECRET!, { expiresIn: '15m' });
  const refreshToken = randomBytes(48).toString('hex');
  await repo.saveRefreshToken(userId, sha256(refreshToken));
  return { accessToken, refreshToken };
}

export async function register(target: string, password: string, role: 'CUSTOMER' | 'CHEF') {
  const existing = await repo.findByTarget(target);
  if (existing && (existing.phoneVerified || existing.role === 'ADMIN')) {
    throw new AppError(409, 'Account already exists. Please log in.');
  }

  await repo.saveUnverified(target, await bcrypt.hash(password, 12), role);
  await sendOtp(target);
  return { message: 'OTP sent successfully.' };
}

export async function verifyOtp(target: string, code: string) {
  const otp = await repo.latestOtp(target);
  const fail = new AppError(400, 'Invalid or expired OTP.');

  if (!otp || otp.expiresAt < new Date()) throw fail;
  if ((await repo.countAttempt(otp.id)).count === 0) throw fail; // max 5 attempts
  if (otp.codeHash !== sha256(target + code)) throw fail;
  if ((await repo.deleteOtp(otp.id)).count === 0) throw fail; // single use

  await repo.markVerified(target);
  return { message: 'Account verified successfully.' };
}

export async function login(target: string, password: string) {
  const user = await repo.findForLogin(target);
  if (!user || !(await bcrypt.compare(password, user.passwordHash))) {
    throw new AppError(401, 'Incorrect phone/email or password.');
  }
  if (!user.phoneVerified) {
    throw new AppError(403, 'Please verify your account with OTP.');
  }
  checkChefApproved(user);

  return { ...(await createTokens(user.id)), user: { id: user.id, role: user.role } };
}

export async function refresh(token: string) {
  const fail = new AppError(401, 'Session expired. Please log in again.');
  const saved = await repo.findRefreshToken(sha256(token));
  if (!saved || saved.expiresAt < new Date()) throw fail;
  if ((await repo.deleteRefreshToken(saved.tokenHash)).count === 0) throw fail;

  const user = await repo.findById(saved.userId);
  if (!user) throw fail;
  checkChefApproved(user);

  return createTokens(user.id);
}

export async function logout(token: string) {
  await repo.deleteRefreshToken(sha256(token));
  return { message: 'Logged out successfully.' };
}

export async function forgotPassword(target: string) {
  if (await repo.findByTarget(target)) await sendOtp(target);
  return { message: 'If the account exists, an OTP has been sent.' };
}

export async function resetPassword(target: string, code: string, password: string) {
  await verifyOtp(target, code);
  const user = await repo.findByTarget(target);
  if (!user) throw new AppError(400, 'Invalid or expired OTP.');
  await repo.resetPassword(user.id, await bcrypt.hash(password, 12));
  return { message: 'Password changed. Please log in.' };
}