import { createHmac, timingSafeEqual } from 'node:crypto';
import { Prisma } from '@prisma/client';
import { Router } from 'express';
import { z } from 'zod';
import { db } from '../../config/db.js';
import { AppError } from '../../middleware/error.js';
import { validate } from '../../middleware/validate.js';
import { buildQuote, quoteSchema, today } from '../plans/plans.service.js';

const createSchema = quoteSchema.extend({
  chefId: z.string().uuid(),
  addressId: z.string({ error: 'Choose a delivery address.' }).uuid('Choose a delivery address.'),
  useWallet: z.boolean(),
});
const verifySchema = z.object({ orderId: z.string(), paymentId: z.string(), signature: z.string() });
type Input = z.infer<typeof createSchema>;
type Tx = Prisma.TransactionClient;

const serializable = { isolationLevel: 'Serializable' as const };

async function balance(tx: Tx, userId: string) {
  const sum = await tx.walletTransaction.aggregate({ where: { userId }, _sum: { amountPaise: true } });
  return sum._sum.amountPaise ?? 0;
}

async function activate(tx: Tx, userId: string, input: Input, total: number, walletPaise: number, ref: string) {
  const quote = await buildQuote(userId, input);

  await tx.subscription.updateMany({
    where: { userId, endDate: { lt: today() } },
    data: { activeKey: null },
  });
  if (await tx.subscription.findUnique({ where: { activeKey: userId } })) {
    throw new AppError(409, 'You already have an active plan.');
  }
  if (walletPaise > 0) {
    if ((await balance(tx, userId)) < walletPaise) throw new AppError(400, 'Not enough wallet balance.');
    await tx.walletTransaction.create({
      data: { userId, mealId: ref, amountPaise: -walletPaise, note: 'Used for plan' },
    });
  }

  const pricePaise = Math.floor((total * 100) / quote.mealCount);
  await tx.subscription.create({
    data: {
      userId,
      activeKey: userId,
      planCode: input.code,
      chefId: input.chefId,
      addressId: input.addressId,
      days: input.days,
      total,
      startDate: quote.startDate,
      endDate: quote.endDate,
      meals: {
        create: quote.dates.flatMap((date) => input.meals.map((slot) => ({ date, slot, pricePaise }))),
      },
    },
  });
}

export const paymentRoutes = Router();

paymentRoutes.post('/create', validate(createSchema), async (req, res) => {
  const userId = res.locals.user.id as string;
  const input = req.body as Input;

  const chef = await db.chefProfile.findFirst({ where: { id: input.chefId, status: 'APPROVED' } });
  if (!chef) throw new AppError(400, 'This chef is not available.');
  const address = await db.address.findFirst({ where: { id: input.addressId, userId } });
  if (!address) throw new AppError(400, 'Choose a delivery address.');
  const active = await db.subscription.findFirst({
    where: { activeKey: userId, endDate: { gte: today() } },
  });
  if (active) throw new AppError(409, 'You already have an active plan.');

  const { total } = await buildQuote(userId, input);
  const totalPaise = total * 100;
  let walletPaise = input.useWallet ? Math.max(0, Math.min(await balance(db, userId), totalPaise)) : 0;
  if (totalPaise - walletPaise > 0 && totalPaise - walletPaise < 100) walletPaise = totalPaise - 100;
  const onlinePaise = totalPaise - walletPaise;

  if (onlinePaise === 0) {
    await db.$transaction((tx) => activate(tx, userId, input, total, walletPaise, 'wallet'), serializable);
    return void res.json({ paid: true });
  }

  const keyId = process.env.RAZORPAY_KEY_ID;
  const secret = process.env.RAZORPAY_KEY_SECRET;
  if (!keyId || !secret) throw new AppError(500, 'Payments are not set up.');

  const response = await fetch('https://api.razorpay.com/v1/orders', {
    method: 'POST',
    headers: {
      Authorization: `Basic ${Buffer.from(`${keyId}:${secret}`).toString('base64')}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({ amount: onlinePaise, currency: 'INR' }),
    signal: AbortSignal.timeout(10_000),
  });
  if (!response.ok) {
    console.error('Razorpay error:', await response.text());
    throw new AppError(502, 'Could not start payment. Please try again.');
  }
  const order = (await response.json()) as { id: string };

  await db.paymentOrder.create({
    data: { id: order.id, userId, input, total, walletPaise, onlinePaise },
  });
  res.json({ paid: false, keyId, orderId: order.id, amount: onlinePaise });
});

paymentRoutes.post('/verify', validate(verifySchema), async (req, res) => {
  const userId = res.locals.user.id as string;
  const { orderId, paymentId, signature } = req.body as z.infer<typeof verifySchema>;

  const expected = createHmac('sha256', process.env.RAZORPAY_KEY_SECRET!)
    .update(`${orderId}|${paymentId}`)
    .digest('hex');
  if (signature.length !== expected.length || !timingSafeEqual(Buffer.from(signature), Buffer.from(expected))) {
    throw new AppError(400, 'Payment verification failed.');
  }

  const order = await db.paymentOrder.findFirst({ where: { id: orderId, userId } });
  if (!order) throw new AppError(404, 'Order not found.');

  const claim = (tx: Tx, status: string) =>
    tx.paymentOrder.updateMany({ where: { id: orderId, status: 'CREATED' }, data: { status, paymentId } });

  try {
    await db.$transaction(async (tx) => {
      if ((await claim(tx, 'PAID')).count === 0) return;
      await activate(tx, userId, order.input as unknown as Input, order.total, order.walletPaise, orderId);
    }, serializable);
  } catch (error) {
    if (!(error instanceof AppError)) throw error;
    await db.$transaction(async (tx) => {
      if ((await claim(tx, 'CREDITED')).count === 0) return;
      await tx.walletTransaction.create({
        data: { userId, mealId: orderId, amountPaise: order.onlinePaise, note: 'Payment returned to wallet' },
      });
    });
    throw new AppError(409, `${error.message} Paid amount added to your wallet.`);
  }
  res.json({ message: 'Plan activated.' });
});