import { NotFoundError } from '../../errors/domain.error.js';
import type { ExpenseRepository } from '../../repositories/expense.repository.js';

export class DeleteExpenseUseCase {
  constructor(private expenseRepo: ExpenseRepository) {}

  async execute(id: string, userId: string): Promise<void> {
    const existing = await this.expenseRepo.findById(id, userId);
    if (!existing) {
      throw new NotFoundError('Expense not found');
    }
    await this.expenseRepo.delete(id, userId);
  }
}
