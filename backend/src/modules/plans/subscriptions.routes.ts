import { Router } from 'express';
import { z } from 'zod';
import { db } from '../../config/db.js';
import { AppError } from '../../middleware/error.js';
import { validate } from '../../middleware/validate.js';
import { buildQuote, quoteSchema, today } from './plans.service.js';

const schema = quoteSchema.extend({ chefId: z.string().uuid() });
const toggleSchema = z.object({ isOn: z.boolean() });
const day = (date: Date) => date.toISOString().slice(0, 10);

const cutoffHour: Record<string, number> = { Lunch: 9, Dinner: 15 }; // India time
// Sirf aaj ka meal, cut-off se pehle
const canChange = (date: Date, slot: string) =>
  date.getTime() === today().getTime() &&
  Date.now() < date.getTime() + (cutoffHour[slot]! - 5.5) * 3_600_000;

const menu: Record<string, [string, number][]> = {
  Lunch: [['Dal, Roti, Seasonal Sabzi, Salad', 620], ['Rajma Chawal, Raita', 650], ['Paneer Sabzi, Roti, Rice', 700]],
  Dinner: [['Roti, Mixed Veg, Curd', 520], ['Khichdi, Kadhi, Salad', 480], ['Roti, Chana Masala, Salad', 560]],
};

export const subscriptionRoutes = Router();

subscriptionRoutes.get('/me', async (_req, res) => {
  const userId = res.locals.user.id as string;
  const sub = await db.subscription.findFirst({
    where: { activeKey: userId, endDate: { gte: today() } },
    include: { meals: { orderBy: [{ date: 'asc' }, { slot: 'desc' }] } },
  });
  const wallet = await db.walletTransaction.aggregate({
    where: { userId },
    _sum: { amountPaise: true },
  });
  const walletPaise = wallet._sum.amountPaise ?? 0;
  if (!sub) return void res.json({ subscription: null, walletPaise });

  const chef = await db.chefProfile.findUnique({
    where: { id: sub.chefId },
    select: { user: { select: { name: true } } },
  });

  res.json({
    walletPaise,
    subscription: {
      planCode: sub.planCode,
      chefName: chef?.user.name ?? '-',
      startDate: day(sub.startDate),
      endDate: day(sub.endDate),
      total: sub.total,
      meals: sub.meals.map((meal) => {
        const list = menu[meal.slot]!;
        const [items, calories] = list[meal.date.getUTCDate() % list.length]!;
        return {
          id: meal.id,
          date: day(meal.date),
          slot: meal.slot,
          isOn: meal.isOn,
          canChange: canChange(meal.date, meal.slot),
          items,
          calories,
        };
      }),
    },
  });
});

subscriptionRoutes.get('/history', async (_req, res) => {
  const userId = res.locals.user.id as string;
  const subs = await db.subscription.findMany({
    where: { userId },
    include: { meals: { orderBy: [{ date: 'desc' }, { slot: 'asc' }] } },
    orderBy: { startDate: 'desc' },
  });
  const wallet = await db.walletTransaction.findMany({
    where: { userId },
    orderBy: { createdAt: 'desc' },
    take: 100,
  });

  res.json({
    meals: subs.flatMap((s) =>
      s.meals.map((m) => ({
        date: day(m.date),
        title: `${m.slot} · ${s.planCode} plan`,
        status: !m.isOn ? 'Off' : m.date < today() ? 'Past' : 'Upcoming',
        amountPaise: m.pricePaise,
      })),
    ),
    plans: subs.map((s) => ({
      date: day(s.startDate),
      title: `${s.planCode} plan till ${day(s.endDate)}`,
      status: s.endDate < today() ? 'Ended' : 'Active',
      amountPaise: s.total * 100,
    })),
    wallet: wallet.map((w) => ({
      date: day(new Date(w.createdAt.getTime() + 5.5 * 3_600_000)),
      title: w.note,
      status: w.amountPaise > 0 ? 'Added' : 'Used',
      amountPaise: Math.abs(w.amountPaise),
    })),
  });
});

subscriptionRoutes.patch('/meals/:id', validate(toggleSchema), async (req, res) => {
  const userId = res.locals.user.id as string;
  const { isOn } = req.body as z.infer<typeof toggleSchema>;

  await db.$transaction(
    async (tx) => {
      const meal = await tx.scheduledMeal.findFirst({
        where: { id: String(req.params.id), subscription: { userId } },
      });
      if (!meal) throw new AppError(404, 'Meal not found.');
      if (!canChange(meal.date, meal.slot)) {
        throw new AppError(400, "Only today's meal can be changed, before cut-off.");
      }
      if (meal.isOn === isOn) return;

      if (isOn) {
        const wallet = await tx.walletTransaction.aggregate({
          where: { userId },
          _sum: { amountPaise: true },
        });
        if ((wallet._sum.amountPaise ?? 0) < meal.pricePaise) {
          throw new AppError(400, 'Not enough wallet balance.');
        }
      }

      await tx.scheduledMeal.update({ where: { id: meal.id }, data: { isOn } });
      await tx.walletTransaction.create({
        data: {
          userId,
          mealId: meal.id,
          amountPaise: isOn ? -meal.pricePaise : meal.pricePaise,
          note: `${meal.slot} turned ${isOn ? 'on' : 'off'}`,
        },
      });
    },
    { isolationLevel: 'Serializable' },
  );
  res.json({ message: isOn ? 'Meal turned on.' : 'Meal off. Amount added to wallet.' });
});

subscriptionRoutes.post('/activate-test', validate(schema), async (req, res) => {
  if (process.env.NODE_ENV === 'production') throw new AppError(404, 'Not found.');

  const userId = res.locals.user.id as string;
  const input = req.body as z.infer<typeof schema>;

  const chef = await db.chefProfile.findFirst({ where: { id: input.chefId, status: 'APPROVED' } });
  if (!chef) throw new AppError(400, 'This chef is not available.');

  const quote = await buildQuote(userId, input);
  const pricePaise = Math.floor((quote.total * 100) / quote.mealCount);

  await db.subscription.updateMany({
    where: { userId, endDate: { lt: today() } },
    data: { activeKey: null },
  });
  if (await db.subscription.findUnique({ where: { activeKey: userId } })) {
    throw new AppError(409, 'You already have an active plan.');
  }

  await db.subscription.create({
    data: {
      userId,
      activeKey: userId,
      planCode: input.code,
      chefId: input.chefId,
      days: input.days,
      total: quote.total,
      startDate: quote.startDate,
      endDate: quote.endDate,
      meals: {
        create: quote.dates.flatMap((date) =>
          input.meals.map((slot) => ({ date, slot, pricePaise })),
        ),
      },
    },
  });
  res.status(201).json({ message: 'Test plan activated.' });
});