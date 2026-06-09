import type { Response } from 'express';
import { CreateExpenseUseCase } from '../../domain/usecases/expenses/create-expense.usecase.js';
import { DeleteExpenseUseCase } from '../../domain/usecases/expenses/delete-expense.usecase.js';
import { GetExpensesUseCase } from '../../domain/usecases/expenses/get-expenses.usecase.js';
import { UpdateExpenseUseCase } from '../../domain/usecases/expenses/update-expense.usecase.js';
import { createExpenseSchema, updateExpenseSchema } from '../dto/schemas.js';
import type { AuthenticatedRequest } from '../middleware/auth.middleware.js';

export class ExpenseController {
  constructor(
    private getExpensesUseCase: GetExpensesUseCase,
    private createExpenseUseCase: CreateExpenseUseCase,
    private updateExpenseUseCase: UpdateExpenseUseCase,
    private deleteExpenseUseCase: DeleteExpenseUseCase,
  ) {}

  list = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const { date, from, to } = req.query;
    const expenses = await this.getExpensesUseCase.execute({
      userId: req.userId!,
      date: date ? new Date(date as string) : undefined,
      from: from ? new Date(from as string) : undefined,
      to: to ? new Date(to as string) : undefined,
    });
    res.json(expenses);
  };

  create = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const input = createExpenseSchema.parse(req.body);
    const expense = await this.createExpenseUseCase.execute({
      userId: req.userId!,
      categoryId: input.categoryId,
      amount: input.amount,
      description: input.description,
      expenseDate: new Date(input.expenseDate),
    });
    res.status(201).json(expense);
  };

  update = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const input = updateExpenseSchema.parse(req.body);
    const id = req.params.id as string;
    const expense = await this.updateExpenseUseCase.execute({
      id,
      userId: req.userId!,
      data: {
        categoryId: input.categoryId,
        amount: input.amount,
        description: input.description,
        expenseDate: input.expenseDate ? new Date(input.expenseDate) : undefined,
      },
    });
    res.json(expense);
  };

  delete = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    await this.deleteExpenseUseCase.execute(req.params.id as string, req.userId!);
    res.status(204).send();
  };
}
