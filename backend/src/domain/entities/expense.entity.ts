export interface Expense {
  id: string;
  userId: string;
  categoryId: string;
  amount: number;
  description: string | null;
  expenseDate: Date;
  createdAt: Date;
  category?: {
    id: string;
    name: string;
    icon: string;
    color: string;
  };
}

export interface CreateExpenseInput {
  userId: string;
  categoryId: string;
  amount: number;
  description?: string;
  expenseDate: Date;
}

export interface UpdateExpenseInput {
  categoryId?: string;
  amount?: number;
  description?: string;
  expenseDate?: Date;
}
