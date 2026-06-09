import { NotFoundError, ValidationError } from '../../errors/domain.error.js';
import type { Expense, UpdateExpenseInput } from '../../entities/expense.entity.js';
import type { CategoryRepository } from '../../repositories/category.repository.js';
import type { ExpenseRepository } from '../../repositories/expense.repository.js';

export interface UpdateExpenseParams {
  id: string;
  userId: string;
  data: UpdateExpenseInput;
}

export class UpdateExpenseUseCase {
  constructor(
    private expenseRepo: ExpenseRepository,
    private categoryRepo: CategoryRepository,
  ) {}

  async execute(params: UpdateExpenseParams): Promise<Expense> {
    const existing = await this.expenseRepo.findById(params.id, params.userId);
    if (!existing) {
      throw new NotFoundError('Expense not found');
    }

    if (params.data.amount !== undefined && params.data.amount <= 0) {
      throw new ValidationError('Amount must be positive');
    }

    if (params.data.categoryId) {
      const valid = await this.categoryRepo.belongsToUser(params.data.categoryId, params.userId);
      if (!valid) {
        throw new ValidationError('Invalid category');
      }
    }

    if (params.data.expenseDate) {
      const today = new Date();
      today.setHours(23, 59, 59, 999);
      if (params.data.expenseDate > today) {
        throw new ValidationError('Expense date cannot be in the future');
      }
    }

    return this.expenseRepo.update(params.id, params.userId, params.data);
  }
}
