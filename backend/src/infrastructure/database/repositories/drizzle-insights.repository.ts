import { and, desc, eq, gte, lte, sql } from 'drizzle-orm';
import type {
  BudgetAlert,
  CategoryBreakdown,
  DailyTrendPoint,
  InsightsPeriod,
  InsightsSummary,
} from '../../../domain/entities/insights.entity.js';
import type { InsightsRepository } from '../../../domain/repositories/insights.repository.js';
import { db } from '../connection.js';
import { budgets, categories, expenses } from '../schema.js';

function formatDate(d: Date): string {
  return d.toISOString().split('T')[0]!;
}

function getPeriodRange(period: InsightsPeriod): { from: Date; to: Date; prevFrom: Date; prevTo: Date } {
  const now = new Date();
  const to = new Date(now);
  to.setHours(23, 59, 59, 999);

  if (period === 'week') {
    const from = new Date(now);
    from.setDate(now.getDate() - 6);
    from.setHours(0, 0, 0, 0);

    const prevTo = new Date(from);
    prevTo.setDate(prevTo.getDate() - 1);
    prevTo.setHours(23, 59, 59, 999);

    const prevFrom = new Date(prevTo);
    prevFrom.setDate(prevTo.getDate() - 6);
    prevFrom.setHours(0, 0, 0, 0);

    return { from, to, prevFrom, prevTo };
  }

  const from = new Date(now.getFullYear(), now.getMonth(), 1);
  const prevTo = new Date(from);
  prevTo.setDate(prevTo.getDate() - 1);
  const prevFrom = new Date(prevTo.getFullYear(), prevTo.getMonth(), 1);

  return { from, to, prevFrom, prevTo };
}

export class DrizzleInsightsRepository implements InsightsRepository {
  async getSummary(userId: string, period: InsightsPeriod): Promise<InsightsSummary> {
    const { from, to, prevFrom, prevTo } = getPeriodRange(period);
    const fromStr = formatDate(from);
    const toStr = formatDate(to);
    const prevFromStr = formatDate(prevFrom);
    const prevToStr = formatDate(prevTo);

    const [periodTotalResult] = await db
      .select({ total: sql<string>`coalesce(sum(${expenses.amount}), 0)` })
      .from(expenses)
      .where(
        and(
          eq(expenses.userId, userId),
          gte(expenses.expenseDate, fromStr),
          lte(expenses.expenseDate, toStr),
        ),
      );

    const [prevTotalResult] = await db
      .select({ total: sql<string>`coalesce(sum(${expenses.amount}), 0)` })
      .from(expenses)
      .where(
        and(
          eq(expenses.userId, userId),
          gte(expenses.expenseDate, prevFromStr),
          lte(expenses.expenseDate, prevToStr),
        ),
      );

    const periodTotal = Number(periodTotalResult?.total ?? 0);
    const previousPeriodTotal = Number(prevTotalResult?.total ?? 0);
    const changePercent =
      previousPeriodTotal > 0
        ? Math.round(((periodTotal - previousPeriodTotal) / previousPeriodTotal) * 1000) / 10
        : periodTotal > 0
          ? 100
          : 0;

    const categoryRows = await db
      .select({
        categoryId: categories.id,
        name: categories.name,
        color: categories.color,
        amount: sql<string>`coalesce(sum(${expenses.amount}), 0)`,
      })
      .from(expenses)
      .innerJoin(categories, eq(expenses.categoryId, categories.id))
      .where(
        and(
          eq(expenses.userId, userId),
          gte(expenses.expenseDate, fromStr),
          lte(expenses.expenseDate, toStr),
        ),
      )
      .groupBy(categories.id, categories.name, categories.color)
      .orderBy(desc(sql`sum(${expenses.amount})`));

    const categoryBreakdown: CategoryBreakdown[] = categoryRows.map((row) => ({
      categoryId: row.categoryId,
      name: row.name,
      amount: Number(row.amount),
      percent: periodTotal > 0 ? Math.round((Number(row.amount) / periodTotal) * 1000) / 10 : 0,
      color: row.color,
    }));

    const dailyRows = await db
      .select({
        date: expenses.expenseDate,
        total: sql<string>`coalesce(sum(${expenses.amount}), 0)`,
      })
      .from(expenses)
      .where(
        and(
          eq(expenses.userId, userId),
          gte(expenses.expenseDate, fromStr),
          lte(expenses.expenseDate, toStr),
        ),
      )
      .groupBy(expenses.expenseDate)
      .orderBy(expenses.expenseDate);

    const dailyTrend: DailyTrendPoint[] = dailyRows.map((row) => ({
      date: row.date,
      total: Number(row.total),
    }));

    const userBudgets = await db
      .select({ budget: budgets, category: categories })
      .from(budgets)
      .leftJoin(categories, eq(budgets.categoryId, categories.id))
      .where(eq(budgets.userId, userId));

    const budgetAlerts: BudgetAlert[] = [];
    for (const { budget, category } of userBudgets) {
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
        spent = periodTotal;
      }

      budgetAlerts.push({
        categoryId: budget.categoryId,
        category: category?.name ?? 'Overall',
        spent,
        limit: Number(budget.amount),
        isOverBudget: spent > Number(budget.amount),
      });
    }

    const [biggest] = await db
      .select({
        id: expenses.id,
        amount: expenses.amount,
        description: expenses.description,
        expenseDate: expenses.expenseDate,
        categoryName: categories.name,
      })
      .from(expenses)
      .innerJoin(categories, eq(expenses.categoryId, categories.id))
      .where(
        and(
          eq(expenses.userId, userId),
          gte(expenses.expenseDate, fromStr),
          lte(expenses.expenseDate, toStr),
        ),
      )
      .orderBy(desc(expenses.amount))
      .limit(1);

    const dayCount = Math.max(
      1,
      Math.ceil((to.getTime() - from.getTime()) / (1000 * 60 * 60 * 24)) + 1,
    );
    const averageDailySpend = Math.round((periodTotal / dayCount) * 100) / 100;

    return {
      period,
      periodTotal,
      previousPeriodTotal,
      changePercent,
      categoryBreakdown,
      dailyTrend,
      budgetAlerts,
      topCategory: categoryBreakdown[0] ?? null,
      biggestExpense: biggest
        ? {
            id: biggest.id,
            amount: Number(biggest.amount),
            description: biggest.description,
            category: biggest.categoryName,
            expenseDate: biggest.expenseDate,
          }
        : null,
      averageDailySpend,
      narrativeInsights: [],
    };
  }
}
