import { eq, isNull, or } from 'drizzle-orm';
import type { Category } from '../../../domain/entities/category.entity.js';
import type { CategoryRepository } from '../../../domain/repositories/category.repository.js';
import { db } from '../connection.js';
import { categories } from '../schema.js';

const DEFAULT_CATEGORIES = [
  { name: 'Food', icon: 'restaurant', color: '#EF4444' },
  { name: 'Transport', icon: 'directions_car', color: '#3B82F6' },
  { name: 'Shopping', icon: 'shopping_bag', color: '#8B5CF6' },
  { name: 'Bills', icon: 'receipt_long', color: '#F59E0B' },
  { name: 'Entertainment', icon: 'movie', color: '#EC4899' },
  { name: 'Health', icon: 'favorite', color: '#10B981' },
  { name: 'Other', icon: 'more_horiz', color: '#6B7280' },
];

function mapCategory(row: typeof categories.$inferSelect): Category {
  return {
    id: row.id,
    userId: row.userId,
    name: row.name,
    icon: row.icon,
    color: row.color,
  };
}

export class DrizzleCategoryRepository implements CategoryRepository {
  async findAllForUser(userId: string): Promise<Category[]> {
    const rows = await db
      .select()
      .from(categories)
      .where(or(eq(categories.userId, userId), isNull(categories.userId)));
    return rows.map(mapCategory);
  }

  async findById(id: string): Promise<Category | null> {
    const [row] = await db.select().from(categories).where(eq(categories.id, id)).limit(1);
    return row ? mapCategory(row) : null;
  }

  async seedDefaultsForUser(userId: string): Promise<Category[]> {
    const rows = await db
      .insert(categories)
      .values(DEFAULT_CATEGORIES.map((c) => ({ ...c, userId })))
      .returning();
    return rows.map(mapCategory);
  }

  async belongsToUser(categoryId: string, userId: string): Promise<boolean> {
    const [row] = await db
      .select()
      .from(categories)
      .where(eq(categories.id, categoryId))
      .limit(1);
    if (!row) return false;
    return row.userId === null || row.userId === userId;
  }
}
