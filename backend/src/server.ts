import express from 'express';
import { db } from './config/db.js';
import { errorHandler } from './middleware/error.js';
import { authRoutes } from './modules/auth/auth.routes.js';



const app = express();
app.use(express.json());

app.get('/health', async (_req, res) => {
  const users = await db.user.count();
  res.json({ ok: true, users });
});

app.use(errorHandler);

app.use('/auth', authRoutes);


app.listen(4000, () => console.log('API: http://localhost:4000'));