import cors from 'cors';
import express from 'express';
import { db } from './config/db.js';
import { requireAuth } from './middleware/auth.js';
import { errorHandler } from './middleware/error.js';
import { authRoutes } from './modules/auth/auth.routes.js';
import { catalogRoutes } from './modules/catalog/catalog.routes.js';
import { planRoutes } from './modules/plans/plans.routes.js';
import { profileRoutes } from './modules/profile/profile.routes.js';

const app = express();
const allowed = process.env.WEB_ORIGINS?.split(',') ?? [];

app.use(
  cors({
    origin: process.env.NODE_ENV === 'production' ? allowed : /^http:\/\/localhost:\d+$/,
  }),
);
app.use(express.json());

app.get('/health', async (_req, res) => {
  const users = await db.user.count();
  res.json({ ok: true, users });
});

app.use('/auth', authRoutes);
app.use('/catalog', catalogRoutes);
app.use('/plans', planRoutes);
app.use('/profile', requireAuth, profileRoutes);
app.use(errorHandler);

app.listen(4000, () => console.log('API: http://localhost:4000'));