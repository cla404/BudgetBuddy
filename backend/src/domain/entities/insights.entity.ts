export type InsightsPeriod = 'week' | 'month';

export interface CategoryBreakdown {
  categoryId: string;
  name: string;
  amount: number;
  percent: number;
  color: string;
}

export interface DailyTrendPoint {
  date: string;
  total: number;
}

export interface BudgetAlert {
  categoryId: string | null;
  category: string;
  spent: number;
  limit: number;
  isOverBudget: boolean;
}

export interface InsightsSummary {
  period: InsightsPeriod;
  periodTotal: number;
  previousPeriodTotal: number;
  changePercent: number;
  categoryBreakdown: CategoryBreakdown[];
  dailyTrend: DailyTrendPoint[];
  budgetAlerts: BudgetAlert[];
  topCategory: CategoryBreakdown | null;
  biggestExpense: {
    id: string;
    amount: number;
    description: string | null;
    category: string;
    expenseDate: string;
  } | null;
  averageDailySpend: number;
  narrativeInsights: string[];
}
