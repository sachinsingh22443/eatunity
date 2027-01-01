import { db } from '../config/db.js';

const places = [
  { email: 'chef1@sample.test', lat: 26.853, lng: 75.805 }, // Malviya Nagar
  { email: 'chef2@sample.test', lat: 26.87, lng: 75.79 }, // Gopalpura
  { email: 'chef3@sample.test', lat: 26.85, lng: 75.765 }, // Mansarovar
];
for (const { email, lat, lng } of places) {
  await db.chefProfile.updateMany({ where: { user: { email } }, data: { lat, lng } });
}
console.log('Chef locations added.');
await db.$disconnect();