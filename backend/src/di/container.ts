import { OpenAiInsightsService } from '../infrastructure/ai/openai-insights.service.js';
import { BcryptPasswordService } from '../infrastructure/auth/bcrypt.service.js';
import { JwtTokenService } from '../infrastructure/auth/jwt.service.js';
import { DrizzleBudgetRepository } from '../infrastructure/database/repositories/drizzle-budget.repository.js';
import { DrizzleCategoryRepository } from '../infrastructure/database/repositories/drizzle-category.repository.js';
import { DrizzleExpenseRepository } from '../infrastructure/database/repositories/drizzle-expense.repository.js';
import { DrizzleInsightsRepository } from '../infrastructure/database/repositories/drizzle-insights.repository.js';
import { DrizzleUserRepository } from '../infrastructure/database/repositories/drizzle-user.repository.js';
import { LoginUseCase } from '../domain/usecases/auth/login.usecase.js';
import { GetCurrentUserUseCase } from '../domain/usecases/auth/get-current-user.usecase.js';
import { RegisterUseCase } from '../domain/usecases/auth/register.usecase.js';
import { CreateCategoryUseCase } from '../domain/usecases/categories/create-category.usecase.js';
import { DeleteCategoryUseCase } from '../domain/usecases/categories/delete-category.usecase.js';
import { GetCategoriesUseCase } from '../domain/usecases/categories/get-categories.usecase.js';
import { GetBudgetProgressUseCase, GetBudgetsUseCase } from '../domain/usecases/budgets/get-budgets.usecase.js';
import { DeleteBudgetUseCase } from '../domain/usecases/budgets/delete-budget.usecase.js';
import { SetBudgetUseCase } from '../domain/usecases/budgets/set-budget.usecase.js';
import { UpdateBudgetUseCase } from '../domain/usecases/budgets/update-budget.usecase.js';
import { CreateExpenseUseCase } from '../domain/usecases/expenses/create-expense.usecase.js';
import { DeleteExpenseUseCase } from '../domain/usecases/expenses/delete-expense.usecase.js';
import { GetExpensesUseCase } from '../domain/usecases/expenses/get-expenses.usecase.js';
import { UpdateExpenseUseCase } from '../domain/usecases/expenses/update-expense.usecase.js';
import { GetInsightsUseCase } from '../domain/usecases/insights/get-insights.usecase.js';
import { AuthController } from '../presentation/controllers/auth.controller.js';
import { BudgetController } from '../presentation/controllers/budget.controller.js';
import { CategoryController } from '../presentation/controllers/category.controller.js';
import { ExpenseController } from '../presentation/controllers/expense.controller.js';
import { InsightsController } from '../presentation/controllers/insights.controller.js';
import { createAuthMiddleware } from '../presentation/middleware/auth.middleware.js';

const userRepo = new DrizzleUserRepository();
const categoryRepo = new DrizzleCategoryRepository();
const expenseRepo = new DrizzleExpenseRepository();
const budgetRepo = new DrizzleBudgetRepository();
const insightsRepo = new DrizzleInsightsRepository();

const passwordService = new BcryptPasswordService();
const tokenService = new JwtTokenService();
const aiInsightsService = new OpenAiInsightsService();

const registerUseCase = new RegisterUseCase(userRepo, categoryRepo, passwordService, tokenService);
const loginUseCase = new LoginUseCase(userRepo, passwordService, tokenService);
const getCurrentUserUseCase = new GetCurrentUserUseCase(userRepo);

const getExpensesUseCase = new GetExpensesUseCase(expenseRepo);
const createExpenseUseCase = new CreateExpenseUseCase(expenseRepo, categoryRepo);
const updateExpenseUseCase = new UpdateExpenseUseCase(expenseRepo, categoryRepo);
const deleteExpenseUseCase = new DeleteExpenseUseCase(expenseRepo);

const getCategoriesUseCase = new GetCategoriesUseCase(categoryRepo);
const createCategoryUseCase = new CreateCategoryUseCase(categoryRepo);
const deleteCategoryUseCase = new DeleteCategoryUseCase(categoryRepo, expenseRepo);

const getBudgetsUseCase = new GetBudgetsUseCase(budgetRepo);
const setBudgetUseCase = new SetBudgetUseCase(budgetRepo, categoryRepo);
const updateBudgetUseCase = new UpdateBudgetUseCase(budgetRepo, categoryRepo);
const deleteBudgetUseCase = new DeleteBudgetUseCase(budgetRepo);
const getBudgetProgressUseCase = new GetBudgetProgressUseCase(budgetRepo);

const getInsightsUseCase = new GetInsightsUseCase(insightsRepo, aiInsightsService);

export const authController = new AuthController(registerUseCase, loginUseCase, getCurrentUserUseCase);
export const expenseController = new ExpenseController(
  getExpensesUseCase,
  createExpenseUseCase,
  updateExpenseUseCase,
  deleteExpenseUseCase,
);
export const categoryController = new CategoryController(
  getCategoriesUseCase,
  createCategoryUseCase,
  deleteCategoryUseCase,
);
export const budgetController = new BudgetController(
  getBudgetsUseCase,
  setBudgetUseCase,
  updateBudgetUseCase,
  deleteBudgetUseCase,
  getBudgetProgressUseCase,
);
export const insightsController = new InsightsController(getInsightsUseCase);
export const authMiddleware = createAuthMiddleware(tokenService);
