import { NotFoundError } from '../../errors/domain.error.js';
import type { BudgetRepository } from '../../repositories/budget.repository.js';

export class DeleteBudgetUseCase {
  constructor(private budgetRepo: BudgetRepository) {}

  async execute(id: string, userId: string): Promise<void> {
    const existing = await this.budgetRepo.findById(id, userId);
    if (!existing) {
      throw new NotFoundError('Budget not found');
    }

    await this.budgetRepo.delete(id, userId);
  }
}
