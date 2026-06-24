import { Router } from 'express';
import type { AuthController } from '../controllers/auth.controller.js';
import type { BudgetController } from '../controllers/budget.controller.js';
import type { CategoryController } from '../controllers/category.controller.js';
import type { ExpenseController } from '../controllers/expense.controller.js';
import type { InsightsController } from '../controllers/insights.controller.js';
import type { AuthenticatedRequest } from '../middleware/auth.middleware.js';

export function createRoutes(
  authController: AuthController,
  expenseController: ExpenseController,
  categoryController: CategoryController,
  budgetController: BudgetController,
  insightsController: InsightsController,
  authMiddleware: (req: AuthenticatedRequest, res: import('express').Response, next: import('express').NextFunction) => void,
): Router {
  const router = Router();

  router.post('/auth/register', (req, res, next) => {
    authController.register(req, res).catch(next);
  });
  router.post('/auth/login', (req, res, next) => {
    authController.login(req, res).catch(next);
  });
  router.get('/auth/me', authMiddleware, (req, res, next) => {
    authController.me(req, res).catch(next);
  });

  router.get('/expenses', authMiddleware, (req, res, next) => {
    expenseController.list(req, res).catch(next);
  });
  router.post('/expenses', authMiddleware, (req, res, next) => {
    expenseController.create(req, res).catch(next);
  });
  router.put('/expenses/:id', authMiddleware, (req, res, next) => {
    expenseController.update(req, res).catch(next);
  });
  router.delete('/expenses/:id', authMiddleware, (req, res, next) => {
    expenseController.delete(req, res).catch(next);
  });

  router.get('/categories', authMiddleware, (req, res, next) => {
    categoryController.list(req, res).catch(next);
  });
  router.post('/categories', authMiddleware, (req, res, next) => {
    categoryController.create(req, res).catch(next);
  });
  router.delete('/categories/:id', authMiddleware, (req, res, next) => {
    categoryController.delete(req, res).catch(next);
  });

  router.get('/budgets', authMiddleware, (req, res, next) => {
    budgetController.list(req, res).catch(next);
  });
  router.post('/budgets', authMiddleware, (req, res, next) => {
    budgetController.create(req, res).catch(next);
  });
  router.put('/budgets/:id', authMiddleware, (req, res, next) => {
    budgetController.update(req, res).catch(next);
  });
  router.delete('/budgets/:id', authMiddleware, (req, res, next) => {
    budgetController.delete(req, res).catch(next);
  });
  router.get('/budgets/progress', authMiddleware, (req, res, next) => {
    budgetController.progress(req, res).catch(next);
  });

  router.get('/insights', authMiddleware, (req, res, next) => {
    insightsController.get(req, res).catch(next);
  });

  router.get('/health', (_req, res) => {
    res.json({ status: 'ok' });
  });

  return router;
}
