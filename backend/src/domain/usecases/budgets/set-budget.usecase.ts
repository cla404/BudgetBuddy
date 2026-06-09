import { ValidationError } from '../../errors/domain.error.js';
import type { Budget, CreateBudgetInput } from '../../entities/budget.entity.js';
import type { BudgetRepository } from '../../repositories/budget.repository.js';
import type { CategoryRepository } from '../../repositories/category.repository.js';

export class SetBudgetUseCase {
  constructor(
    private budgetRepo: BudgetRepository,
    private categoryRepo: CategoryRepository,
  ) {}

  async execute(input: CreateBudgetInput): Promise<Budget> {
    if (input.amount <= 0) {
      throw new ValidationError('Budget amount must be positive');
    }

    if (input.categoryId) {
      const valid = await this.categoryRepo.belongsToUser(input.categoryId, input.userId);
      if (!valid) {
        throw new ValidationError('Invalid category');
      }
    }

    return this.budgetRepo.upsert(input);
  }
}
