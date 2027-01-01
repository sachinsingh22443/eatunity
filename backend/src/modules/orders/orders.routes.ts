import { createHmac, timingSafeEqual } from 'node:crypto';
import { Prisma } from '@prisma/client';
import { Router } from 'express';
import { z } from 'zod';
import { db } from '../../config/db.js';
import { isNear } from '../../config/distance.js';
import { orderCutoff, pricing } from '../../config/pricing.js';
import { AppError } from '../../middleware/error.js';
import { validate } from '../../middleware/validate.js';
import { today } from '../plans/plans.service.js';

const items = z
  .array(z.object({
    dishId: z.string().uuid(),
    when: z.enum(['Today Breakfast', 'Today Lunch', 'Today Dinner', 'Tomorrow']),
    qty: z.number().int().min(1).max(20),
  }))
  .min(1)
  .max(10)
  .refine((list) => new Set(list.map((i) => i.dishId + i.when)).size === list.length, 'Duplicate item.');
const quoteSchema = z.object({ items, addressId: z.string().uuid('Choose a delivery address.') });
const createSchema = quoteSchema.extend({ method: z.enum(['ONLINE', 'COD']), useWallet: z.boolean() });
const verifySchema = z.object({ paymentId: z.string(), signature: z.string() });
type Tx = Prisma.TransactionClient;
const serializable = { isolationLevel: 'Serializable' as const };

async function price(userId: string, input: z.infer<typeof quoteSchema>) {
  const address = await db.address.findFirst({ where: { id: input.addressId, userId } });
  if (!address) throw new AppError(400, 'Choose a delivery address.');

  const lines = [];
  for (const item of input.items) {
    const dish = await db.dish.findFirst({
      where: { id: item.dishId, chef: { status: 'APPROVED' } },
      include: { chef: true },
    });
    if (!dish) throw new AppError(400, 'A dish is no longer available.');
    if (!isNear(dish.chef, address)) throw new AppError(400, `${dish.name} is not delivered to this address.`);

    const tomorrow = item.when === 'Tomorrow';
    const slot = tomorrow ? 'Tomorrow' : item.when.slice(6);
    const date = new Date(today().getTime() + (tomorrow ? 86_400_000 : 0));

    if (tomorrow) {
      const special = await db.special.findFirst({ where: { dishId: dish.id, date } });
      if (!special || special.totalPlates - special.soldPlates < item.qty) {
        throw new AppError(400, `Not enough plates of ${dish.name}.`);
      }
    } else {
      const planned = await db.menuEntry.findFirst({ where: { dishId: dish.id, date, slot } });
      if (!planned || Date.now() >= date.getTime() + (orderCutoff[slot]! - 5.5) * 3_600_000) {
        throw new AppError(400, `Ordering time for ${dish.name} is over.`);
      }
    }
    lines.push({ dishId: dish.id, chefId: dish.chefId, name: dish.name, price: dish.price, qty: item.qty, slot, date });
  }

  const subtotal = lines.reduce((sum, l) => sum + l.price * l.qty, 0);
  const deliveries = new Set(lines.map((l) => `${l.chefId}-${l.slot}`)).size;
  const deliveryFee = deliveries * pricing.deliveryFee;
  const tax = Math.round(subtotal * pricing.taxRate);
  return { lines, subtotal, deliveryFee, tax, total: subtotal + deliveryFee + tax };
}

// Plates aur wallet, dono ek hi transaction mein
async function place(tx: Tx, orderId: string) {
  const order = await tx.order.findUniqueOrThrow({ where: { id: orderId }, include: { items: true } });

  for (const item of order.items.filter((i) => i.slot === 'Tomorrow')) {
    const special = await tx.special.findFirst({ where: { dishId: item.dishId, date: item.date } });
    const done = special && (await tx.special.updateMany({
      where: { id: special.id, soldPlates: { lte: special.totalPlates - item.qty } },
      data: { soldPlates: { increment: item.qty } },
    }));
    if (!done?.count) throw new AppError(409, `${item.name} is sold out.`);
  }

  if (order.walletPaise > 0) {
    const sum = await tx.walletTransaction.aggregate({ where: { userId: order.userId }, _sum: { amountPaise: true } });
    if ((sum._sum.amountPaise ?? 0) < order.walletPaise) throw new AppError(409, 'Not enough wallet balance.');
    await tx.walletTransaction.create({
      data: { userId: order.userId, mealId: order.id, amountPaise: -order.walletPaise, note: 'Used for food order' },
    });
  }
}

export const orderRoutes = Router();

orderRoutes.post('/quote', validate(quoteSchema), async (req, res) => {
  const { lines, ...bill } = await price(res.locals.user.id, req.body);
  res.json(bill);
});

orderRoutes.post('/', validate(createSchema), async (req, res) => {
  const userId = res.locals.user.id as string;
  const input = req.body as z.infer<typeof createSchema>;
  const { lines, total } = await price(userId, input);

  const sum = await db.walletTransaction.aggregate({ where: { userId }, _sum: { amountPaise: true } });
  let walletPaise = input.useWallet ? Math.max(0, Math.min(sum._sum.amountPaise ?? 0, total * 100)) : 0;
  const rest = total * 100 - walletPaise;
  if (rest > 0 && rest < 100) walletPaise = total * 100 - 100;
  const payable = total * 100 - walletPaise;
  const online = input.method === 'ONLINE' && payable > 0;

  const data = {
    userId, addressId: input.addressId, method: input.method, total, walletPaise,
    paid: payable === 0, items: { create: lines },
  };

  if (!online) {
    const order = await db.$transaction(async (tx) => {
      const created = await tx.order.create({ data: { ...data, status: 'PLACED' } });
      await place(tx, created.id);
      return created;
    }, serializable);
    return void res.status(201).json({ placed: true, orderId: order.id });
  }

  const keyId = process.env.RAZORPAY_KEY_ID!;
  const response = await fetch('https://api.razorpay.com/v1/orders', {
    method: 'POST',
    headers: {
      Authorization: `Basic ${Buffer.from(`${keyId}:${process.env.RAZORPAY_KEY_SECRET}`).toString('base64')}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({ amount: payable, currency: 'INR' }),
    signal: AbortSignal.timeout(10_000),
  });
  if (!response.ok) throw new AppError(502, 'Could not start payment. Please try again.');
  const razorpay = (await response.json()) as { id: string };

  const order = await db.order.create({ data: { ...data, status: 'PENDING_PAYMENT', razorpayId: razorpay.id } });
  res.status(201).json({ placed: false, orderId: order.id, keyId, razorpayId: razorpay.id, amount: payable });
});

orderRoutes.post('/:id/verify', validate(verifySchema), async (req, res) => {
  const userId = res.locals.user.id as string;
  const { paymentId, signature } = req.body as z.infer<typeof verifySchema>;
  const order = await db.order.findFirst({ where: { id: String(req.params.id), userId } });
  if (!order?.razorpayId) throw new AppError(404, 'Order not found.');

  const expected = createHmac('sha256', process.env.RAZORPAY_KEY_SECRET!)
    .update(`${order.razorpayId}|${paymentId}`).digest('hex');
  if (signature.length !== expected.length || !timingSafeEqual(Buffer.from(signature), Buffer.from(expected))) {
    throw new AppError(400, 'Payment verification failed.');
  }

  const claim = (tx: Tx, status: string) => tx.order.updateMany({
    where: { id: order.id, status: 'PENDING_PAYMENT' },
    data: { status, paid: true, paymentId },
  });
  try {
    await db.$transaction(async (tx) => {
      if ((await claim(tx, 'PLACED')).count) await place(tx, order.id);
    }, serializable);
  } catch (error) {
    if (!(error instanceof AppError)) throw error;
    await db.$transaction(async (tx) => {
      if (!(await claim(tx, 'CANCELLED')).count) return;
      await tx.walletTransaction.create({
        data: { userId, mealId: order.id, amountPaise: order.total * 100 - order.walletPaise, note: 'Payment returned to wallet' },
      });
    });
    throw new AppError(409, `${error.message} Paid amount added to your wallet.`);
  }
  res.json({ placed: true });
});


const canCancel = (order: { status: string; items: { slot: string; date: Date }[] }) =>
  order.status === 'PLACED' &&
  order.items.every((i) => {
    const hour = i.slot === 'Tomorrow' ? 0 : orderCutoff[i.slot]!;
    return Date.now() < i.date.getTime() + (hour - 5.5) * 3_600_000;
  });

orderRoutes.get('/', async (_req, res) => {
  const orders = await db.order.findMany({
    where: { userId: res.locals.user.id, status: { not: 'PENDING_PAYMENT' } },
    include: { items: true },
    orderBy: { createdAt: 'desc' },
    take: 50,
  });
  res.json(orders.map((o) => ({ ...o, canCancel: canCancel(o) })));
});

orderRoutes.post('/:id/cancel', async (req, res) => {
  const userId = res.locals.user.id as string;

  await db.$transaction(async (tx) => {
    const order = await tx.order.findFirst({
      where: { id: String(req.params.id), userId },
      include: { items: true },
    });
    if (!order) throw new AppError(404, 'Order not found.');
    if (!canCancel(order)) throw new AppError(400, 'This order can no longer be cancelled.');

    await tx.order.update({ where: { id: order.id }, data: { status: 'CANCELLED' } });
    for (const item of order.items.filter((i) => i.slot === 'Tomorrow')) {
      await tx.special.updateMany({
        where: { dishId: item.dishId, date: item.date },
        data: { soldPlates: { decrement: item.qty } },
      });
    }
    const refund = order.paid ? order.total * 100 : order.walletPaise;
    if (refund > 0) {
      await tx.walletTransaction.create({
        data: { userId, mealId: order.id, amountPaise: refund, note: 'Order cancelled' },
      });
    }
  }, serializable);

  res.json({ message: 'Order cancelled.' });
});