export const pricing = {
  mealRate: 60,
  minDailyBudget: 160,
  discount: { 7: 0.03, 15: 0.05, 30: 0.1 } as Record<number, number>,
  deliveryFee: 40,
  taxRate: 0.05,
};

export const orderCutoff: Record<string, number> = { Breakfast: 7, Lunch: 11, Dinner: 18 }; // IST