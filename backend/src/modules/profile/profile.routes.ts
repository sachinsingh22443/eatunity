import { Router } from 'express';
import { z } from 'zod';
import { db } from '../../config/db.js';
import { AppError } from '../../middleware/error.js';
import { validate } from '../../middleware/validate.js';

const num = (min: number, max: number, message: string) =>
  z.number({ error: message }).int(message).min(min, message).max(max, message);

const schema = z.object({
  fullName: z.string().trim().min(2, 'Enter your name.').max(60),
  age: num(18, 80, 'Age must be between 18 and 80.'),
  gender: z.enum(['MALE', 'FEMALE', 'OTHER'], { error: 'Select gender.' }),
  heightCm: num(120, 230, 'Enter height in cm (120-230).'),
  weightKg: num(30, 250, 'Enter weight in kg (30-250).'),
  goal: z.enum(['GAIN', 'LOSS', 'MAINTAIN'], { error: 'Select a goal.' }),
  food: z.enum(['VEG', 'NON_VEG', 'VEGAN', 'EGG'], { error: 'Select food preference.' }),
  dailyBudget: num(50, 5000, 'Daily budget must be between 50 and 5000.').nullable().optional(),
  deliveryTime: z.enum(['BREAKFAST', 'LUNCH', 'DINNER']).nullable().optional(),
  address: z.string().trim().min(10, 'Enter your complete address.').max(300),
});

export const profileRoutes = Router();

profileRoutes.put('/health', validate(schema), async (req, res) => {
  const data = req.body as z.infer<typeof schema>;
  const { age, gender, heightCm, weightKg, goal } = data;

  if (goal === 'LOSS' && weightKg / (heightCm / 100) ** 2 < 18.5) {
    throw new AppError(400, 'Weight loss is not advised for your height and weight. Please consult a doctor.');
  }

  const userId = res.locals.user.id as string;
  await db.healthProfile.upsert({ where: { userId }, update: data, create: { userId, ...data } });

  // Estimate only (Mifflin-St Jeor, light activity)
  const bmr = 10 * weightKg + 6.25 * heightCm - 5 * age + { MALE: 5, FEMALE: -161, OTHER: -78 }[gender];
  const factor = { LOSS: 0.85, MAINTAIN: 1, GAIN: 1.1 }[goal];
  const calories = Math.round(Math.max(bmr, bmr * 1.4 * factor));
  const protein = Math.round(Math.min(weightKg * (goal === 'MAINTAIN' ? 1.2 : 1.6), 180));
  const fats = Math.round((calories * 0.25) / 9);
  const carbs = Math.max(0, Math.round((calories - protein * 4 - fats * 9) / 4));

  res.json({ calories, protein, carbs, fats });
});