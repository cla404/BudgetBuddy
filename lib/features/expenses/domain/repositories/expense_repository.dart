import '../../../../core/utils/either.dart';
import '../entities/expense.dart';

abstract class ExpenseRepository {
  Future<Result<List<Expense>>> getExpenses(GetExpensesParams params);
  Future<Result<Expense>> createExpense(CreateExpenseParams params);
  Future<Result<Expense>> updateExpense(UpdateExpenseParams params);
  Future<Result<void>> deleteExpense(String id);
  Future<Result<List<Category>>> getCategories();
  Future<Result<Category>> createCategory(CreateCategoryParams params);
  Future<Result<void>> deleteCategory(String id);
}
