import { and, eq, gte, lte, sql } from 'drizzle-orm';
import type {
  CreateExpenseInput,
  Expense,
  UpdateExpenseInput,
} from '../../../domain/entities/expense.entity.js';
import type { ExpenseRepository } from '../../../domain/repositories/expense.repository.js';
import { db } from '../connection.js';
import { categories, expenses } from '../schema.js';

function formatDate(d: Date): string {
  return d.toISOString().split('T')[0]!;
}

function mapExpense(
  row: typeof expenses.$inferSelect,
  category?: typeof categories.$inferSelect,
): Expense {
  return {
    id: row.id,
    userId: row.userId,
    categoryId: row.categoryId,
    amount: Number(row.amount),
    description: row.description,
    expenseDate: new Date(row.expenseDate),
    createdAt: row.createdAt,
    category: category
      ? {
          id: category.id,
          name: category.name,
          icon: category.icon,
          color: category.color,
        }
      : undefined,
  };
}

export class DrizzleExpenseRepository implements ExpenseRepository {
  async findByDateRange(userId: string, from: Date, to: Date): Promise<Expense[]> {
    const rows = await db
      .select({ expense: expenses, category: categories })
      .from(expenses)
      .innerJoin(categories, eq(expenses.categoryId, categories.id))
      .where(
        and(
          eq(expenses.userId, userId),
          gte(expenses.expenseDate, formatDate(from)),
          lte(expenses.expenseDate, formatDate(to)),
        ),
      )
      .orderBy(sql`${expenses.expenseDate} desc, ${expenses.createdAt} desc`);

    return rows.map((r) => mapExpense(r.expense, r.category));
  }

  async findByDate(userId: string, date: Date): Promise<Expense[]> {
    const dateStr = formatDate(date);
    const rows = await db
      .select({ expense: expenses, category: categories })
      .from(expenses)
      .innerJoin(categories, eq(expenses.categoryId, categories.id))
      .where(and(eq(expenses.userId, userId), eq(expenses.expenseDate, dateStr)))
      .orderBy(sql`${expenses.createdAt} desc`);

    return rows.map((r) => mapExpense(r.expense, r.category));
  }

  async findById(id: string, userId: string): Promise<Expense | null> {
    const [row] = await db
      .select({ expense: expenses, category: categories })
      .from(expenses)
      .innerJoin(categories, eq(expenses.categoryId, categories.id))
      .where(and(eq(expenses.id, id), eq(expenses.userId, userId)))
      .limit(1);

    return row ? mapExpense(row.expense, row.category) : null;
  }

  async create(input: CreateExpenseInput): Promise<Expense> {
    const [row] = await db
      .insert(expenses)
      .values({
        userId: input.userId,
        categoryId: input.categoryId,
        amount: input.amount.toFixed(2),
        description: input.description ?? null,
        expenseDate: formatDate(input.expenseDate),
      })
      .returning();

    const category = await db
      .select()
      .from(categories)
      .where(eq(categories.id, input.categoryId))
      .limit(1);

    return mapExpense(row, category[0]);
  }

  async update(id: string, userId: string, data: UpdateExpenseInput): Promise<Expense> {
    const updateData: Partial<typeof expenses.$inferInsert> = {};
    if (data.categoryId !== undefined) updateData.categoryId = data.categoryId;
    if (data.amount !== undefined) updateData.amount = data.amount.toFixed(2);
    if (data.description !== undefined) updateData.description = data.description;
    if (data.expenseDate !== undefined) updateData.expenseDate = formatDate(data.expenseDate);

    const [row] = await db
      .update(expenses)
      .set(updateData)
      .where(and(eq(expenses.id, id), eq(expenses.userId, userId)))
      .returning();

    const [category] = await db
      .select()
      .from(categories)
      .where(eq(categories.id, row!.categoryId))
      .limit(1);

    return mapExpense(row!, category);
  }

  async delete(id: string, userId: string): Promise<void> {
    await db.delete(expenses).where(and(eq(expenses.id, id), eq(expenses.userId, userId)));
  }

  async getTotalInRange(userId: string, from: Date, to: Date): Promise<number> {
    const [result] = await db
      .select({ total: sql<string>`coalesce(sum(${expenses.amount}), 0)` })
      .from(expenses)
      .where(
        and(
          eq(expenses.userId, userId),
          gte(expenses.expenseDate, formatDate(from)),
          lte(expenses.expenseDate, formatDate(to)),
        ),
      );

    return Number(result?.total ?? 0);
  }

  async countByCategory(categoryId: string, userId: string): Promise<number> {
    const [result] = await db
      .select({ count: sql<string>`count(*)` })
      .from(expenses)
      .where(and(eq(expenses.categoryId, categoryId), eq(expenses.userId, userId)));

    return Number(result?.count ?? 0);
  }
}
