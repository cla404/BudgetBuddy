import type { Category } from '../entities/category.entity.js';

export interface CategoryRepository {
  findAllForUser(userId: string): Promise<Category[]>;
  findById(id: string): Promise<Category | null>;
  seedDefaultsForUser(userId: string): Promise<Category[]>;
  belongsToUser(categoryId: string, userId: string): Promise<boolean>;
}
