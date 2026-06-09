import { NotFoundError, ValidationError } from '../../errors/domain.error.js';
import type { Budget, UpdateBudgetInput } from '../../entities/budget.entity.js';
import type { BudgetRepository } from '../../repositories/budget.repository.js';
import type { CategoryRepository } from '../../repositories/category.repository.js';

export interface UpdateBudgetParams {
  id: string;
  userId: string;
  data: UpdateBudgetInput;
}

export class UpdateBudgetUseCase {
  constructor(
    private budgetRepo: BudgetRepository,
    private categoryRepo: CategoryRepository,
  ) {}

  async execute(params: UpdateBudgetParams): Promise<Budget> {
    const existing = await this.budgetRepo.findById(params.id, params.userId);
    if (!existing) {
      throw new NotFoundError('Budget not found');
    }

    if (params.data.amount !== undefined && params.data.amount <= 0) {
      throw new ValidationError('Budget amount must be positive');
    }

    if (params.data.categoryId) {
      const valid = await this.categoryRepo.belongsToUser(params.data.categoryId, params.userId);
      if (!valid) {
        throw new ValidationError('Invalid category');
      }
    }

    return this.budgetRepo.update(params.id, params.userId, params.data);
  }
}
