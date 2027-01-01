import type { RequestHandler } from 'express';
import { AppError } from '../middleware/error.js';
import { db } from './db.js';

export const RADIUS_KM = 10;
type Point = { lat: number | null; lng: number | null };

export function isNear(a: Point, b: Point) {
  if (a.lat == null || a.lng == null || b.lat == null || b.lng == null) return false;
  const rad = Math.PI / 180;
  const h =
    Math.sin(((b.lat - a.lat) * rad) / 2) ** 2 +
    Math.cos(a.lat * rad) * Math.cos(b.lat * rad) * Math.sin(((b.lng - a.lng) * rad) / 2) ** 2;
  return 2 * 6371 * Math.asin(Math.sqrt(h)) <= RADIUS_KM;
}

// Payment se pehle check
export const chefInRange: RequestHandler = async (req, res, next) => {
  const { chefId, addressId } = req.body ?? {};
  if (typeof chefId !== 'string' || typeof addressId !== 'string') return next();

  const chef = await db.chefProfile.findUnique({ where: { id: chefId } });
  const address = await db.address.findFirst({ where: { id: addressId, userId: res.locals.user.id } });
  if (chef && address && !isNear(chef, address)) {
    throw new AppError(400, `This chef does not deliver to this address (${RADIUS_KM} km limit).`);
  }
  next();
};