import 'dotenv/config';
import cors from 'cors';
import express from 'express';
import {
  authController,
  authMiddleware,
  budgetController,
  categoryController,
  expenseController,
  insightsController,
} from './di/container.js';
import { errorHandler } from './presentation/errors/error-handler.js';
import { createRoutes } from './presentation/routes/index.js';

const app = express();
const port = Number(process.env.PORT) || 3000;

app.use(cors());
app.use(express.json());

app.use(
  createRoutes(
    authController,
    expenseController,
    categoryController,
    budgetController,
    insightsController,
    authMiddleware,
  ),
);

app.use(errorHandler);

app.listen(port, '0.0.0.0', () => {
  console.log(`BudgetBuddy API running on http://0.0.0.0:${port}`);
});
