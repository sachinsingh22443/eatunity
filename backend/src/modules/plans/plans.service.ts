import { z } from 'zod';
import { db } from '../../config/db.js';
import { pricing } from '../../config/pricing.js';
import { AppError } from '../../middleware/error.js';

export const quoteSchema = z.object({
  code: z.enum(['normal', 'gym', 'premium']),
  days: z.union([z.literal(7), z.literal(15), z.literal(30)]),
  meals: z.array(z.enum(['Lunch', 'Dinner'])).min(1).max(2)
    .refine((m) => new Set(m).size === m.length, 'Duplicate meal.'),
  skipDays: z.array(z.number().int().min(1).max(7)).max(6).default([]),
});

// Aaj ki India date
export const today = () => new Date(new Date(Date.now() + 5.5 * 3_600_000).toISOString().slice(0, 10));

export async function buildQuote(userId: string, input: z.infer<typeof quoteSchema>) {
  const { code, days, meals, skipDays } = input;
  const start = today().getTime() + 86_400_000; // kal se

  const dates = Array.from({ length: days }, (_, i) => new Date(start + i * 86_400_000))
    .filter((date) => !skipDays.includes(date.getUTCDay() || 7));
  const mealCount = dates.length * meals.length;

  let gross = mealCount * pricing.mealRate;
  if (code !== 'normal') {
    const profile = await db.healthProfile.findUnique({ where: { userId } });
    if (!profile?.dailyBudget || profile.dailyBudget < pricing.minDailyBudget) {
      throw new AppError(400, `Minimum daily budget is ₹${pricing.minDailyBudget}.`);
    }
    gross = profile.dailyBudget * dates.length;
  }
  const total = Math.round(gross * (1 - (pricing.discount[days] ?? 0)));

  return {
    dates,
    startDate: new Date(start),
    endDate: new Date(start + (days - 1) * 86_400_000),
    deliveryDays: dates.length,
    mealCount,
    gross,
    discount: gross - total,
    total,
  };
}