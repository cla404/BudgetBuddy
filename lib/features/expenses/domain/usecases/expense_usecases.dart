import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/either.dart';
import '../entities/expense.dart';
import '../repositories/expense_repository.dart';

class GetExpensesUseCase implements UseCase<List<Expense>, GetExpensesParams> {
  GetExpensesUseCase(this._repository);
  final ExpenseRepository _repository;

  @override
  Future<Result<List<Expense>>> call(GetExpensesParams params) =>
      _repository.getExpenses(params);
}

class CreateExpenseUseCase implements UseCase<Expense, CreateExpenseParams> {
  CreateExpenseUseCase(this._repository);
  final ExpenseRepository _repository;

  @override
  Future<Result<Expense>> call(CreateExpenseParams params) =>
      _repository.createExpense(params);
}

class UpdateExpenseUseCase implements UseCase<Expense, UpdateExpenseParams> {
  UpdateExpenseUseCase(this._repository);
  final ExpenseRepository _repository;

  @override
  Future<Result<Expense>> call(UpdateExpenseParams params) =>
      _repository.updateExpense(params);
}

class DeleteExpenseUseCase implements UseCase<void, String> {
  DeleteExpenseUseCase(this._repository);
  final ExpenseRepository _repository;

  @override
  Future<Result<void>> call(String params) => _repository.deleteExpense(params);
}

class GetCategoriesUseCase implements UseCase<List<Category>, NoParams> {
  GetCategoriesUseCase(this._repository);
  final ExpenseRepository _repository;

  @override
  Future<Result<List<Category>>> call(NoParams params) =>
      _repository.getCategories();
}
