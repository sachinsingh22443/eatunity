import { Router } from 'express';
import { rateLimit } from 'express-rate-limit';
import { z } from 'zod';
import { db } from '../../config/db.js';
import { AppError } from '../../middleware/error.js';
import { validate } from '../../middleware/validate.js';

const schema = z.object({
  label: z.enum(['Home', 'Office', 'Other']),
  area: z.string().trim().min(3, 'Enter your area.').max(150),
  flat: z.string().trim().min(1, 'Enter flat or house number.').max(80),
  landmark: z.string().trim().max(80).optional(),
  pincode: z.string().regex(/^\d{6}$/, 'Enter a 6-digit pincode.'),
  lat: z.number().min(-90).max(90).optional(),
  lng: z.number().min(-180).max(180).optional(),
});

async function google(url: string, init: RequestInit = {}) {
  const res = await fetch(url, { ...init, signal: AbortSignal.timeout(8000) });
  const data: any = await res.json();
  if (!res.ok || (data.status && !['OK', 'ZERO_RESULTS'].includes(data.status))) {
    console.error('Google error:', data.error?.message ?? data.error_message ?? data.status);
    throw new AppError(502, 'Location search is not available. Type your address.');
  }
  return data;
}

const key = () => process.env.GOOGLE_MAPS_API_KEY ?? '';
const geocode = (query: string) =>
  google(`https://maps.googleapis.com/maps/api/geocode/json?${query}&key=${key()}`);
const pinOf = (parts: any[] = []) =>
  parts.find((p) => p.types.includes('postal_code'))?.long_name ?? '';

export const addressRoutes = Router();

addressRoutes.use(
  rateLimit({ windowMs: 15 * 60_000, limit: 200, skip: () => process.env.NODE_ENV !== 'production' }),
);

addressRoutes.get('/search', async (req, res) => {
  const input = String(req.query.q ?? '').trim();
  if (input.length < 3) return void res.json([]);

  const data = await google('https://places.googleapis.com/v1/places:autocomplete', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', 'X-Goog-Api-Key': key() },
    body: JSON.stringify({
      input,
      includedRegionCodes: ['in'],
      locationBias: { circle: { center: { latitude: 26.9124, longitude: 75.7873 }, radius: 40000 } },
    }),
  });
  res.json((data.suggestions ?? []).map((s: any) => s.placePrediction?.text?.text).filter(Boolean));
});

addressRoutes.get('/reverse', async (req, res) => {
  const lat = Number(req.query.lat);
  const lng = Number(req.query.lng);
  if (!Number.isFinite(lat) || !Number.isFinite(lng)) throw new AppError(400, 'Invalid location.');

  const first = (await geocode(`latlng=${lat},${lng}`)).results[0];
  res.json({ area: first?.formatted_address ?? '', pincode: pinOf(first?.address_components) });
});

addressRoutes.get('/', async (_req, res) => {
  res.json(await db.address.findMany({ where: { userId: res.locals.user.id } }));
});

addressRoutes.post('/', validate(schema), async (req, res) => {
  const data = req.body as z.infer<typeof schema>;

  // Manual address: location server nikalta hai
  if (data.lat === undefined) {
    try {
      const found = (await geocode(`address=${encodeURIComponent(`${data.area}, ${data.pincode}`)}`))
        .results[0]?.geometry.location;
      if (found) Object.assign(data, { lat: found.lat, lng: found.lng });
    } catch {
      // Location na mile tab bhi address save hoga
    }
  }
  res.status(201).json(await db.address.create({ data: { ...data, userId: res.locals.user.id } }));
});

addressRoutes.delete('/:id', async (req, res) => {
  await db.address.deleteMany({ where: { id: String(req.params.id), userId: res.locals.user.id } });
  res.json({ message: 'Address removed.' });
});

