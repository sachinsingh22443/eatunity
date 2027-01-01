import { Router } from 'express';
import { db } from '../../config/db.js';
import { orderCutoff } from '../../config/pricing.js';
import { AppError } from '../../middleware/error.js';

export const dishRoutes = Router();

dishRoutes.get('/:id', async (req, res) => {
  const dish = await db.dish.findFirst({
    where: { id: String(req.params.id), chef: { status: 'APPROVED' } },
    include: { chef: { include: { user: { select: { name: true } } } } },
  });
  if (!dish) throw new AppError(404, 'Dish not found.');

  // Aaj ki India date
  const india = new Date(Date.now() + 5.5 * 3_600_000).toISOString().slice(0, 10);
  const today = new Date(india);

  // Aaj ke menu ka pehla slot jiska cut-off abhi baaki hai
  const entries = await db.menuEntry.findMany({ where: { dishId: dish.id, date: today } });
  const slot = ['Breakfast', 'Lunch', 'Dinner'].find(
    (s) =>
      entries.some((e) => e.slot === s) &&
      Date.now() < today.getTime() + (orderCutoff[s]! - 5.5) * 3_600_000,
  );

  // Tomorrow Special ki bachi hui plates
  const special = await db.special.findFirst({
    where: { dishId: dish.id, date: new Date(today.getTime() + 86_400_000) },
  });

  const { chef, ...data } = dish;
  res.json({
    ...data,
    chefName: chef.user.name,
    todaySlot: slot ?? null,
    specialLeft: special ? special.totalPlates - special.soldPlates : 0,
  });
});