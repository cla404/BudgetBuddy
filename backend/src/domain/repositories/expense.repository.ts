import type {
  CreateExpenseInput,
  Expense,
  UpdateExpenseInput,
} from '../entities/expense.entity.js';

export interface ExpenseRepository {
  findByDateRange(userId: string, from: Date, to: Date): Promise<Expense[]>;
  findByDate(userId: string, date: Date): Promise<Expense[]>;
  findById(id: string, userId: string): Promise<Expense | null>;
  create(input: CreateExpenseInput): Promise<Expense>;
  update(id: string, userId: string, data: UpdateExpenseInput): Promise<Expense>;
  delete(id: string, userId: string): Promise<void>;
  getTotalInRange(userId: string, from: Date, to: Date): Promise<number>;
  countByCategory(categoryId: string, userId: string): Promise<number>;
}
