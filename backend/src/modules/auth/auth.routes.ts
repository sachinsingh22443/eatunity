import { Router } from 'express';
import { rateLimit } from 'express-rate-limit';
import { validate } from '../../middleware/validate.js';
import { requireAuth } from '../../middleware/auth.js';
import { forgotSchema, loginSchema, refreshSchema, registerSchema, resetSchema, verifySchema } from './auth.schema.js';
import * as service from './auth.service.js';

export const authRoutes = Router();

authRoutes.use(
  rateLimit({
    windowMs: 15 * 60_000,
    limit: 30,
    skip: () => process.env.NODE_ENV !== 'production',
  }),
);

authRoutes.post('/register', validate(registerSchema), async (req, res) => {
  const { target, password, role } = req.body;
  res.status(201).json(await service.register(target, password, role));
});

authRoutes.post('/verify-otp', validate(verifySchema), async (req, res) => {
  res.json(await service.verifyOtp(req.body.target, req.body.code));
});

authRoutes.post('/login', validate(loginSchema), async (req, res) => {
  res.json(await service.login(req.body.target, req.body.password));
});

authRoutes.post('/refresh', validate(refreshSchema), async (req, res) => {
  res.json(await service.refresh(req.body.refreshToken));
});

authRoutes.post('/logout', validate(refreshSchema), async (req, res) => {
  res.json(await service.logout(req.body.refreshToken));
});

authRoutes.get('/me', requireAuth, (_req, res) => {
  const { id, phone, email, role } = res.locals.user;
  res.json({ id, phone, email, role });
});

authRoutes.post('/forgot-password', validate(forgotSchema), async (req, res) => {
  res.json(await service.forgotPassword(req.body.target));
});

authRoutes.post('/reset-password', validate(resetSchema), async (req, res) => {
  const { target, code, password } = req.body;
  res.json(await service.resetPassword(target, code, password));
});