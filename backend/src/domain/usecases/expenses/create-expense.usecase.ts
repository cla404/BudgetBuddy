import { ValidationError } from '../../errors/domain.error.js';
import type { CreateExpenseInput, Expense } from '../../entities/expense.entity.js';
import type { CategoryRepository } from '../../repositories/category.repository.js';
import type { ExpenseRepository } from '../../repositories/expense.repository.js';

export class CreateExpenseUseCase {
  constructor(
    private expenseRepo: ExpenseRepository,
    private categoryRepo: CategoryRepository,
  ) {}

  async execute(input: CreateExpenseInput): Promise<Expense> {
    if (input.amount <= 0) {
      throw new ValidationError('Amount must be positive');
    }

    const today = new Date();
    today.setHours(23, 59, 59, 999);
    if (input.expenseDate > today) {
      throw new ValidationError('Expense date cannot be in the future');
    }

    const validCategory = await this.categoryRepo.belongsToUser(input.categoryId, input.userId);
    if (!validCategory) {
      throw new ValidationError('Invalid category');
    }

    return this.expenseRepo.create(input);
  }
}
