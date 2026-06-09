import type { Expense } from '../../entities/expense.entity.js';
import type { ExpenseRepository } from '../../repositories/expense.repository.js';

export interface GetExpensesInput {
  userId: string;
  from?: Date;
  to?: Date;
  date?: Date;
}

export class GetExpensesUseCase {
  constructor(private expenseRepo: ExpenseRepository) {}

  async execute(input: GetExpensesInput): Promise<Expense[]> {
    if (input.date) {
      return this.expenseRepo.findByDate(input.userId, input.date);
    }

    const from = input.from ?? new Date(new Date().setDate(new Date().getDate() - 30));
    const to = input.to ?? new Date();
    return this.expenseRepo.findByDateRange(input.userId, from, to);
  }
}
