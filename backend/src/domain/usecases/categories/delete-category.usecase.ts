import { NotFoundError, ValidationError } from '../../errors/domain.error.js';
import type { CategoryRepository } from '../../repositories/category.repository.js';
import type { ExpenseRepository } from '../../repositories/expense.repository.js';

export class DeleteCategoryUseCase {
  constructor(
    private categoryRepo: CategoryRepository,
    private expenseRepo: ExpenseRepository,
  ) {}

  async execute(id: string, userId: string): Promise<void> {
    const category = await this.categoryRepo.findById(id);
    if (!category || category.userId !== userId) {
      throw new NotFoundError('Category not found');
    }

    const expenseCount = await this.expenseRepo.countByCategory(id, userId);
    if (expenseCount > 0) {
      throw new ValidationError(
        'Cannot delete a category that has expenses. Delete or reassign those expenses first.',
      );
    }

    await this.categoryRepo.delete(id, userId);
  }
}
