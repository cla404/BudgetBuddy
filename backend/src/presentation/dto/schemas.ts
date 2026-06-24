import { z } from 'zod';

export const registerSchema = z.object({
  email: z.string().email(),
  password: z.string().min(6),
  name: z.string().min(1),
});

export const loginSchema = z.object({
  email: z.string().email(),
  password: z.string().min(1),
});

export const createCategorySchema = z.object({
  name: z.string().min(1).max(50),
  icon: z.string().min(1).optional(),
  color: z.string().regex(/^#[0-9A-Fa-f]{6}$/).optional(),
});

export const createExpenseSchema = z.object({
  categoryId: z.string().uuid(),
  amount: z.number().positive(),
  description: z.string().nullable().optional(),
  expenseDate: z.string().regex(/^\d{4}-\d{2}-\d{2}$/),
});

export const updateExpenseSchema = z.object({
  categoryId: z.string().uuid().optional(),
  amount: z.number().positive().optional(),
  description: z.string().nullable().optional(),
  expenseDate: z.string().regex(/^\d{4}-\d{2}-\d{2}$/).optional(),
});

export const updateBudgetSchema = z.object({
  categoryId: z.string().uuid().nullable().optional(),
  amount: z.number().positive().optional(),
  period: z.enum(['weekly', 'monthly']).optional(),
  startDate: z.string().regex(/^\d{4}-\d{2}-\d{2}$/).optional(),
});

export const setBudgetSchema = z.object({
  categoryId: z.string().uuid().nullable().optional(),
  amount: z.number().positive(),
  period: z.enum(['weekly', 'monthly']),
  startDate: z.string().regex(/^\d{4}-\d{2}-\d{2}$/),
});

export const insightsQuerySchema = z.object({
  period: z.enum(['week', 'month']).default('week'),
});
