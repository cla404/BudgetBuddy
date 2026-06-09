import '../../../../core/utils/either.dart';
import '../entities/budget.dart';

abstract class BudgetRepository {
  Future<Result<List<Budget>>> getBudgets();
  Future<Result<Budget>> setBudget(SetBudgetParams params);
  Future<Result<Budget>> updateBudget(UpdateBudgetParams params);
  Future<Result<void>> deleteBudget(String id);
  Future<Result<List<BudgetProgress>>> getBudgetProgress({DateTime? from, DateTime? to});
}
