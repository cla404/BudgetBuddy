export type BudgetPeriod = 'weekly' | 'monthly';

export interface Budget {
  id: string;
  userId: string;
  categoryId: string | null;
  amount: number;
  period: BudgetPeriod;
  startDate: Date;
  category?: {
    id: string;
    name: string;
    icon: string;
    color: string;
  } | null;
}

export interface CreateBudgetInput {
  userId: string;
  categoryId?: string | null;
  amount: number;
  period: BudgetPeriod;
  startDate: Date;
}

export interface UpdateBudgetInput {
  categoryId?: string | null;
  amount?: number;
  period?: BudgetPeriod;
  startDate?: Date;
}

export interface BudgetProgress {
  budget: Budget;
  spent: number;
  remaining: number;
  percentUsed: number;
  isOverBudget: boolean;
}
