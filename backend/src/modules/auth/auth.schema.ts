import { z } from 'zod';

export const registerSchema = z.object({
  target: z
    .string()
    .trim()
    .toLowerCase()
    .regex(/^([6-9]\d{9}|[^\s@]+@[^\s@]+\.[^\s@]+)$/, 'Enter a valid phone number or email.'),
  password: z.string().min(8, 'Password must be at least 8 characters.').max(72),
  role: z.enum(['CUSTOMER', 'CHEF']).default('CUSTOMER'),
});

export const verifySchema = z.object({
  target: registerSchema.shape.target,
  code: z.string().regex(/^\d{6}$/, 'Enter the 6-digit OTP.'),
});

export const loginSchema = z.object({
  target: registerSchema.shape.target,
  password: z.string().min(1, 'Enter your password.').max(72),
});

export const refreshSchema = z.object({ refreshToken: z.string().min(20) });

export const forgotSchema = z.object({ target: registerSchema.shape.target });

export const resetSchema = verifySchema.extend({
  password: registerSchema.shape.password,
});