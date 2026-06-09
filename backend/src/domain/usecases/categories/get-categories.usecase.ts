import type { Category } from '../../entities/category.entity.js';
import type { CategoryRepository } from '../../repositories/category.repository.js';

export class GetCategoriesUseCase {
  constructor(private categoryRepo: CategoryRepository) {}

  async execute(userId: string): Promise<Category[]> {
    return this.categoryRepo.findAllForUser(userId);
  }
}
