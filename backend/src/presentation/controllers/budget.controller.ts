import type { Response } from 'express';
import {
  GetBudgetProgressUseCase,
  GetBudgetsUseCase,
} from '../../domain/usecases/budgets/get-budgets.usecase.js';
import { DeleteBudgetUseCase } from '../../domain/usecases/budgets/delete-budget.usecase.js';
import { SetBudgetUseCase } from '../../domain/usecases/budgets/set-budget.usecase.js';
import { UpdateBudgetUseCase } from '../../domain/usecases/budgets/update-budget.usecase.js';
import { setBudgetSchema, updateBudgetSchema } from '../dto/schemas.js';
import type { AuthenticatedRequest } from '../middleware/auth.middleware.js';

export class BudgetController {
  constructor(
    private getBudgetsUseCase: GetBudgetsUseCase,
    private setBudgetUseCase: SetBudgetUseCase,
    private updateBudgetUseCase: UpdateBudgetUseCase,
    private deleteBudgetUseCase: DeleteBudgetUseCase,
    private getBudgetProgressUseCase: GetBudgetProgressUseCase,
  ) {}

  list = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const budgets = await this.getBudgetsUseCase.execute(req.userId!);
    res.json(budgets);
  };

  create = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const input = setBudgetSchema.parse(req.body);
    const budget = await this.setBudgetUseCase.execute({
      userId: req.userId!,
      categoryId: input.categoryId ?? null,
      amount: input.amount,
      period: input.period,
      startDate: new Date(input.startDate),
    });
    res.status(201).json(budget);
  };

  update = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const input = updateBudgetSchema.parse(req.body);
    const budget = await this.updateBudgetUseCase.execute({
      id: req.params.id as string,
      userId: req.userId!,
      data: {
        categoryId: input.categoryId,
        amount: input.amount,
        period: input.period,
        startDate: input.startDate ? new Date(input.startDate) : undefined,
      },
    });
    res.json(budget);
  };

  delete = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    await this.deleteBudgetUseCase.execute(req.params.id as string, req.userId!);
    res.status(204).send();
  };

  progress = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const { from, to } = req.query;
    const now = new Date();
    const fromDate = from ? new Date(from as string) : new Date(now.getFullYear(), now.getMonth(), 1);
    const toDate = to ? new Date(to as string) : now;

    const progress = await this.getBudgetProgressUseCase.execute(req.userId!, fromDate, toDate);
    res.json(progress);
  };
}
