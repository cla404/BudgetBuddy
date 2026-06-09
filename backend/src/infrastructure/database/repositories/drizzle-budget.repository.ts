import { and, eq, gte, lte, sql } from 'drizzle-orm';
import type {
  Budget,
  BudgetProgress,
  CreateBudgetInput,
  UpdateBudgetInput,
} from '../../../domain/entities/budget.entity.js';
import type { BudgetRepository } from '../../../domain/repositories/budget.repository.js';
import { db } from '../connection.js';
import { budgets, categories, expenses } from '../schema.js';

function formatDate(d: Date): string {
  return d.toISOString().split('T')[0]!;
}

function mapBudget(
  row: typeof budgets.$inferSelect,
  category?: typeof categories.$inferSelect | null,
): Budget {
  return {
    id: row.id,
    userId: row.userId,
    categoryId: row.categoryId,
    amount: Number(row.amount),
    period: row.period,
    startDate: new Date(row.startDate),
    category: category
      ? {
          id: category.id,
          name: category.name,
          icon: category.icon,
          color: category.color,
        }
      : null,
  };
}

export class DrizzleBudgetRepository implements BudgetRepository {
  async findAllForUser(userId: string): Promise<Budget[]> {
    const rows = await db
      .select({ budget: budgets, category: categories })
      .from(budgets)
      .leftJoin(categories, eq(budgets.categoryId, categories.id))
      .where(eq(budgets.userId, userId));

    return rows.map((r) => mapBudget(r.budget, r.category));
  }

  async findById(id: string, userId: string): Promise<Budget | null> {
    const [row] = await db
      .select({ budget: budgets, category: categories })
      .from(budgets)
      .leftJoin(categories, eq(budgets.categoryId, categories.id))
      .where(and(eq(budgets.id, id), eq(budgets.userId, userId)))
      .limit(1);

    return row ? mapBudget(row.budget, row.category) : null;
  }

  async create(input: CreateBudgetInput): Promise<Budget> {
    const [row] = await db
      .insert(budgets)
      .values({
        userId: input.userId,
        categoryId: input.categoryId ?? null,
        amount: input.amount.toFixed(2),
        period: input.period,
        startDate: formatDate(input.startDate),
      })
      .returning();

    let category = null;
    if (input.categoryId) {
      const [cat] = await db
        .select()
        .from(categories)
        .where(eq(categories.id, input.categoryId))
        .limit(1);
      category = cat ?? null;
    }

    return mapBudget(row, category);
  }

  async upsert(input: CreateBudgetInput): Promise<Budget> {
    const existing = await db
      .select()
      .from(budgets)
      .where(
        and(
          eq(budgets.userId, input.userId),
          input.categoryId
            ? eq(budgets.categoryId, input.categoryId)
            : sql`${budgets.categoryId} is null`,
          eq(budgets.period, input.period),
        ),
      )
      .limit(1);

    if (existing[0]) {
      const [row] = await db
        .update(budgets)
        .set({
          amount: input.amount.toFixed(2),
          startDate: formatDate(input.startDate),
        })
        .where(eq(budgets.id, existing[0].id))
        .returning();

      let category = null;
      if (row!.categoryId) {
        const [cat] = await db
          .select()
          .from(categories)
          .where(eq(categories.id, row!.categoryId))
          .limit(1);
        category = cat ?? null;
      }

      return mapBudget(row!, category);
    }

    return this.create(input);
  }

  async update(id: string, userId: string, data: UpdateBudgetInput): Promise<Budget> {
    const updateData: Partial<typeof budgets.$inferInsert> = {};

    if (data.amount !== undefined) updateData.amount = data.amount.toFixed(2);
    if (data.period !== undefined) updateData.period = data.period;
    if (data.startDate !== undefined) updateData.startDate = formatDate(data.startDate);
    if (data.categoryId !== undefined) updateData.categoryId = data.categoryId ?? null;

    const [row] = await db
      .update(budgets)
      .set(updateData)
      .where(and(eq(budgets.id, id), eq(budgets.userId, userId)))
      .returning();

    if (!row) {
      throw new Error('Budget not found');
    }

    let category = null;
    if (row.categoryId) {
      const [cat] = await db
        .select()
        .from(categories)
        .where(eq(categories.id, row.categoryId))
        .limit(1);
      category = cat ?? null;
    }

    return mapBudget(row, category);
  }

  async delete(id: string, userId: string): Promise<void> {
    await db.delete(budgets).where(and(eq(budgets.id, id), eq(budgets.userId, userId)));
  }

  async getProgressForUser(userId: string, from: Date, to: Date): Promise<BudgetProgress[]> {
    const userBudgets = await this.findAllForUser(userId);
    const fromStr = formatDate(from);
    const toStr = formatDate(to);

    const progressList: BudgetProgress[] = [];

    for (const budget of userBudgets) {
      let spent = 0;

      if (budget.categoryId) {
        const [result] = await db
          .select({ total: sql<string>`coalesce(sum(${expenses.amount}), 0)` })
          .from(expenses)
          .where(
            and(
              eq(expenses.userId, userId),
              eq(expenses.categoryId, budget.categoryId),
              gte(expenses.expenseDate, fromStr),
              lte(expenses.expenseDate, toStr),
            ),
          );
        spent = Number(result?.total ?? 0);
      } else {
        const [result] = await db
          .select({ total: sql<string>`coalesce(sum(${expenses.amount}), 0)` })
          .from(expenses)
          .where(
            and(
              eq(expenses.userId, userId),
              gte(expenses.expenseDate, fromStr),
              lte(expenses.expenseDate, toStr),
            ),
          );
        spent = Number(result?.total ?? 0);
      }

      const remaining = budget.amount - spent;
      const percentUsed = budget.amount > 0 ? (spent / budget.amount) * 100 : 0;

      progressList.push({
        budget,
        spent,
        remaining,
        percentUsed: Math.round(percentUsed * 10) / 10,
        isOverBudget: spent > budget.amount,
      });
    }

    return progressList;
  }
}
