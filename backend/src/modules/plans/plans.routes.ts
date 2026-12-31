import { Router } from 'express';
import { db } from '../../config/db.js';
import { requireAuth } from '../../middleware/auth.js';
import { AppError } from '../../middleware/error.js';
import { validate } from '../../middleware/validate.js';
import { buildQuote, quoteSchema } from './plans.service.js';

export const planRoutes = Router();

planRoutes.get('/', async (_req, res) => {
  const plans = await db.plan.findMany({
    where: { active: true },
    orderBy: { sortOrder: 'asc' },
  });
  res.json(plans);
});

planRoutes.get('/:code', async (req, res) => {
  const plan = await db.plan.findFirst({
    where: { code: String(req.params.code), active: true },
  });
  if (!plan) throw new AppError(404, 'Plan not found.');
  res.json(plan);
});

planRoutes.post('/quote', requireAuth, validate(quoteSchema), async (req, res) => {
  const { dates, startDate, endDate, ...quote } = await buildQuote(res.locals.user.id, req.body);
  res.json(quote);
});