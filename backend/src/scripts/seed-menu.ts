import { db } from '../config/db.js';

if (process.env.NODE_ENV === 'production') throw new Error('No sample data in production');

const extra = [
  { name: 'Poha with Sprouts', price: 79 },
  { name: 'Dal Roti Sabzi', price: 129 },
  { name: 'Khichdi Kadhi', price: 119 },
];
const slots = ['Breakfast', 'Lunch', 'Dinner'];
const today = new Date(new Date(Date.now() + 5.5 * 3_600_000).toISOString().slice(0, 10));

const chefs = await db.chefProfile.findMany({
  where: { user: { email: { endsWith: '@sample.test' } } },
});

for (const chef of chefs) {
  const ids: string[] = [];
  for (const dish of extra) {
    const found =
      (await db.dish.findFirst({ where: { chefId: chef.id, name: dish.name } })) ??
      (await db.dish.create({ data: { ...dish, chefId: chef.id } }));
    ids.push(found.id);
  }

  await db.menuEntry.deleteMany({ where: { chefId: chef.id, date: { gte: today } } });
  await db.menuEntry.createMany({
    data: Array.from({ length: 7 }, (_, i) =>
      slots.map((slot, j) => ({
        chefId: chef.id,
        slot,
        date: new Date(today.getTime() + i * 86_400_000),
        dishId: ids[j]!,
      })),
    ).flat(),
  });
}
console.log('Weekly menu added.');
await db.$disconnect();
