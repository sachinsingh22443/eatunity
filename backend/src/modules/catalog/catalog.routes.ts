import { Router } from 'express';
import { db } from '../../config/db.js';
import { AppError } from '../../middleware/error.js';
export const catalogRoutes = Router();

catalogRoutes.get('/chefs', async (_req, res) => {
  const chefs = await db.chefProfile.findMany({
    where: { status: 'APPROVED' },
    select: { id: true, cuisine: true, areas: true, user: { select: { name: true } } },
    take: 10,
  });
  res.json(chefs.map(({ user, ...chef }) => ({ ...chef, name: user.name })));
});

catalogRoutes.get('/specials', async (_req, res) => {
  const tomorrow = new Date(Date.now() + 5.5 * 3_600_000 + 86_400_000).toISOString().slice(0, 10);
  const specials = await db.special.findMany({
    where: { date: new Date(tomorrow), dish: { chef: { status: 'APPROVED' } } },
    include: { dish: { include: { chef: { select: { user: { select: { name: true } } } } } } },
    take: 10,
  });
  res.json(
    specials.map((s) => ({
      id: s.id,
      name: s.dish.name,
      price: s.dish.price,
      chef: s.dish.chef.user.name,
      left: s.totalPlates - s.soldPlates,
    })),
  );
});


catalogRoutes.get('/chefs/:id', async (req, res) => {
  const chef = await db.chefProfile.findFirst({
    where: { id: String(req.params.id), status: 'APPROVED' },
    select: {
      cuisine: true,
      areas: true,
      user: { select: { name: true } },
      dishes: { select: { id: true, name: true, price: true, isVeg: true } },
    },
  });
  if (!chef) throw new AppError(404, 'Chef not found.');
  const { user, ...rest } = chef;
  res.json({ ...rest, name: user.name });
});