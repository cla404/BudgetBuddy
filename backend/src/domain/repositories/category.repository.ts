import type { Category, CreateCategoryInput } from '../entities/category.entity.js';

export interface CategoryRepository {
  findAllForUser(userId: string): Promise<Category[]>;
  findById(id: string): Promise<Category | null>;
  create(input: CreateCategoryInput): Promise<Category>;
  seedDefaultsForUser(userId: string): Promise<Category[]>;
  belongsToUser(categoryId: string, userId: string): Promise<boolean>;
  delete(id: string, userId: string): Promise<void>;
}
