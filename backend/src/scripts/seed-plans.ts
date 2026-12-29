import { db } from '../config/db.js';

const plans = [
  {
    code: 'normal',
    sortOrder: 1,
    name: 'Normal Diet Plan',
    subtitle: 'Healthy homemade meals tailored to your needs',
    about: 'Perfect for those looking to maintain a healthy lifestyle with nutritious home-cooked meals.',
    features: [
      '2 meals per day (Lunch & Dinner)',
      'Customized based on your preferences',
      '100% home-cooked by verified chefs',
      'Macro-balanced meals',
      'Calorie tracking included',
      'Weekly menu variety',
    ],
    pending: ['Free delivery', '24/7 customer support'],
  },
  {
    code: 'gym',
    sortOrder: 2,
    isPopular: true,
    name: 'Gym + Diet Plan',
    subtitle: 'Complete fitness solution with meal plans',
    about: 'Combine nutritious meals with expert gym guidance to achieve your fitness goals faster.',
    features: [
      '2 high-protein meals per day',
      'Gym membership at partner gyms',
      'Personalized workout plans',
      'Pre & post-workout meal timing',
      'Macro-optimized for muscle gain/loss',
      'Weekly progress tracking',
    ],
    pending: ['24/7 chef & gym support', 'Free supplements guide'],
  },
  {
    code: 'premium',
    sortOrder: 3,
    name: 'Gym + Dietitian + Trainer',
    subtitle: 'Ultimate transformation package',
    about: 'Meals, gym, personal dietitian and dedicated gym trainer in one package.',
    features: [
      '3 meals per day + snacks',
      'Gym membership at premium gyms',
      'Personal gym trainer (1-on-1)',
      'Certified dietitian consultation',
      'Weekly body composition analysis',
      'Customized meal & workout plans',
      'Daily progress monitoring',
      'Supplement recommendations',
    ],
    pending: ['Monthly blood test review', '24/7 support (Chef, Gym, Dietitian)'],
  },
];

for (const plan of plans) {
  await db.plan.upsert({ where: { code: plan.code }, update: plan, create: plan });
}

console.log('Plans added.');
await db.$disconnect();