import { db } from '../config/db.js';

if (process.env.NODE_ENV === 'production') throw new Error('No sample data in production');

// Kal ki date (India time)
const tomorrow = new Date(
  new Date(Date.now() + 5.5 * 3_600_000 + 86_400_000).toISOString().slice(0, 10),
);

const chefs = [
  { name: 'Priya Sharma', cuisine: 'North Indian', areas: 'Malviya Nagar, Vaishali Nagar', dish: 'Royal Rajasthani Thali', price: 249, plates: 15 },
  { name: 'Rajesh Kumar', cuisine: 'South Indian', areas: 'Gopalpura, Riddhi Siddhi', dish: 'Masala Dosa Combo', price: 149, plates: 20 },
  { name: 'Anjali Patel', cuisine: 'Gujarati Thali', areas: 'Mansarovar', dish: 'Protein Power Bowl', price: 199, plates: 10 },
];

for (const [i, c] of chefs.entries()) {
  const user = await db.user.upsert({
    where: { email: `chef${i + 1}@sample.test` },
    update: {},
    create: {
      email: `chef${i + 1}@sample.test`,
      name: c.name,
      passwordHash: 'sample-no-login',
      role: 'CHEF',
      chefProfile: {
        create: {
          status: 'APPROVED',
          cuisine: c.cuisine,
          areas: c.areas,
          dishes: { create: { name: c.dish, price: c.price } },
        },
      },
    },
    include: { chefProfile: { include: { dishes: true } } },
  });

  const dishId = user.chefProfile!.dishes[0]!.id;
  await db.special.upsert({
    where: { dishId_date: { dishId, date: tomorrow } },
    update: {},
    create: { dishId, date: tomorrow, totalPlates: c.plates },
  });
}

console.log('Sample chefs and specials added.');
await db.$disconnect();