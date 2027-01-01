import cors from 'cors';
import express from 'express';
import { chefInRange } from './config/distance.js';
import { db } from './config/db.js';
import { requireAuth } from './middleware/auth.js';
import { errorHandler } from './middleware/error.js';
import { addressRoutes } from './modules/address/address.routes.js';
import { authRoutes } from './modules/auth/auth.routes.js';
import { catalogRoutes } from './modules/catalog/catalog.routes.js';
import { paymentRoutes } from './modules/payments/payments.routes.js';
import { planRoutes } from './modules/plans/plans.routes.js';
import { subscriptionRoutes } from './modules/plans/subscriptions.routes.js';
import { profileRoutes } from './modules/profile/profile.routes.js';
import { dishRoutes } from './modules/catalog/dishes.routes.js';
import { orderRoutes } from './modules/orders/orders.routes.js';

const app = express();
const allowed = process.env.WEB_ORIGINS?.split(',') ?? [];

app.use(cors({ origin: process.env.NODE_ENV === 'production' ? allowed : /^http:\/\/localhost:\d+$/ }));
app.use(express.json());
app.use('/images', express.static('public/images'));

app.get('/health', async (_req, res) => {
  res.json({ ok: true, users: await db.user.count() });
});

app.use('/auth', authRoutes);
app.use('/orders', requireAuth, orderRoutes);
app.use('/catalog', catalogRoutes);
app.use('/dishes', dishRoutes);
app.use('/plans', planRoutes);
app.use('/profile', requireAuth, profileRoutes);
app.use('/subscriptions', requireAuth, subscriptionRoutes);
app.use('/payments', requireAuth, chefInRange, paymentRoutes);
app.use('/addresses', requireAuth, addressRoutes);
app.use(errorHandler);

app.listen(4000, () => console.log('API: http://localhost:4000'));