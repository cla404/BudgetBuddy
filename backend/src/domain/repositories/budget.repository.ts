import type {
  Budget,
  BudgetProgress,
  CreateBudgetInput,
  UpdateBudgetInput,
} from '../entities/budget.entity.js';

export interface BudgetRepository {
  findAllForUser(userId: string): Promise<Budget[]>;
  findById(id: string, userId: string): Promise<Budget | null>;
  create(input: CreateBudgetInput): Promise<Budget>;
  upsert(input: CreateBudgetInput): Promise<Budget>;
  update(id: string, userId: string, data: UpdateBudgetInput): Promise<Budget>;
  delete(id: string, userId: string): Promise<void>;
  getProgressForUser(userId: string, from: Date, to: Date): Promise<BudgetProgress[]>;
}
