import type { Budget, BudgetProgress } from '../../entities/budget.entity.js';
import type { BudgetRepository } from '../../repositories/budget.repository.js';

export class GetBudgetsUseCase {
  constructor(private budgetRepo: BudgetRepository) {}

  async execute(userId: string): Promise<Budget[]> {
    return this.budgetRepo.findAllForUser(userId);
  }
}

export class GetBudgetProgressUseCase {
  constructor(private budgetRepo: BudgetRepository) {}

  async execute(userId: string, from: Date, to: Date): Promise<BudgetProgress[]> {
    return this.budgetRepo.getProgressForUser(userId, from, to);
  }
}
