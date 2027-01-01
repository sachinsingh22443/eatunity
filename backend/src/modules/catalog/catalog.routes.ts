import { Router } from 'express';
import { isNear } from '../../config/distance.js';
import { db } from '../../config/db.js';
import { AppError } from '../../middleware/error.js';

export const catalogRoutes = Router();

const indiaDate = (offset = 0) =>
  new Date(Date.now() + 5.5 * 3_600_000 + offset * 86_400_000).toISOString().slice(0, 10);

// Customer ke address ki location
const point = (query: any) => ({
  lat: query.lat ? Number(query.lat) : null,
  lng: query.lng ? Number(query.lng) : null,
});

catalogRoutes.get('/chefs', async (req, res) => {
  const chefs = await db.chefProfile.findMany({
    where: { status: 'APPROVED' },
    select: {
      id: true,
      cuisine: true,
      areas: true,
      lat: true,
      lng: true,
      user: { select: { name: true } },
    },
  });
  res.json(
    chefs
      .filter((chef) => isNear(point(req.query), chef))
      .map(({ user, lat, lng, ...chef }) => ({ ...chef, name: user.name })),
  );
});

catalogRoutes.get('/chefs/:id', async (req, res) => {
  const chef = await db.chefProfile.findFirst({
    where: { id: String(req.params.id), status: 'APPROVED' },
    select: {
      id: true,
      cuisine: true,
      areas: true,
      user: { select: { name: true } },
      dishes: { select: { id: true, name: true, price: true, isVeg: true } },
    },
  });
  if (!chef) throw new AppError(404, 'Chef not found.');

  const entries = await db.menuEntry.findMany({
    where: { chefId: chef.id, date: { gte: new Date(indiaDate()), lte: new Date(indiaDate(6)) } },
  });
  const byId = new Map(chef.dishes.map((d) => [d.id, d]));
  const menu = Array.from({ length: 7 }, (_, i) => {
    const date = indiaDate(i);
    const items = entries
      .filter((e) => e.date.toISOString().startsWith(date) && byId.has(e.dishId))
      .map((e) => ({ slot: e.slot, ...byId.get(e.dishId)! }));
    return { date, items };
  });

  const { user, ...rest } = chef;
  res.json({ ...rest, name: user.name, menu });
});

catalogRoutes.get('/specials', async (req, res) => {
  const specials = await db.special.findMany({
    where: { date: new Date(indiaDate(1)), dish: { chef: { status: 'APPROVED' } } },
    include: { dish: { include: { chef: { include: { user: { select: { name: true } } } } } } },
  });
  res.json(
    specials
      .filter((s) => isNear(point(req.query), s.dish.chef))
      .map((s) => ({
        id: s.id,
        dishId: s.dishId,
        name: s.dish.name,
        price: s.dish.price,
        chef: s.dish.chef.user.name,
        left: s.totalPlates - s.soldPlates,
      })),
  );
});