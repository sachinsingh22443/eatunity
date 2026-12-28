import type { RequestHandler } from 'express';
import jwt from 'jsonwebtoken';
import * as repo from '../modules/auth/auth.repository.js';
import { AppError } from './error.js';

export const requireAuth: RequestHandler = async (req, res, next) => {
  let userId: string;
  try {
    const token = req.headers.authorization?.replace('Bearer ', '') ?? '';
    userId = (jwt.verify(token, process.env.JWT_SECRET!) as { sub: string }).sub;
  } catch {
    throw new AppError(401, 'Please log in.');
  }

  const user = await repo.findById(userId);
  if (!user) throw new AppError(401, 'Please log in.');
  if (user.role === 'CHEF' && user.chefProfile?.status !== 'APPROVED') {
    throw new AppError(403, 'Your chef account is not approved.');
  }
  res.locals.user = user;
  next();
};