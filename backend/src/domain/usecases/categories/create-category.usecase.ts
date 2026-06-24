import { ValidationError } from '../../errors/domain.error.js';
import type { Category, CreateCategoryInput } from '../../entities/category.entity.js';
import type { CategoryRepository } from '../../repositories/category.repository.js';

function capitalizeCategoryName(name: string): string {
  const trimmed = name.trim();
  if (!trimmed) return trimmed;
  return trimmed.charAt(0).toUpperCase() + trimmed.slice(1);
}

export class CreateCategoryUseCase {
  constructor(private categoryRepo: CategoryRepository) {}

  async execute(input: CreateCategoryInput): Promise<Category> {
    const name = capitalizeCategoryName(input.name);
    if (!name) {
      throw new ValidationError('Category name is required');
    }

    const existing = await this.categoryRepo.findAllForUser(input.userId);
    if (existing.some((c) => c.name.toLowerCase() === name.toLowerCase())) {
      throw new ValidationError('A category with this name already exists');
    }

    return this.categoryRepo.create({
      userId: input.userId,
      name,
      icon: input.icon,
      color: input.color,
    });
  }
}
