import { db } from '../config/db.js';
import * as repo from '../modules/auth/auth.repository.js';

const user = await repo.findForLogin(process.argv[2] ?? '');

if (!user?.chefProfile) {
  console.log('Chef not found.');
} else {
  await repo.approveChef(user.id);
  console.log('Chef approved.');
}
await db.$disconnect();