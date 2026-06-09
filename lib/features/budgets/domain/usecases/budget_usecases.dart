import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/either.dart';
import '../entities/budget.dart';
import '../repositories/budget_repository.dart';

class GetBudgetsUseCase implements UseCase<List<Budget>, NoParams> {
  GetBudgetsUseCase(this._repository);
  final BudgetRepository _repository;

  @override
  Future<Result<List<Budget>>> call(NoParams params) => _repository.getBudgets();
}

class SetBudgetUseCase implements UseCase<Budget, SetBudgetParams> {
  SetBudgetUseCase(this._repository);
  final BudgetRepository _repository;

  @override
  Future<Result<Budget>> call(SetBudgetParams params) => _repository.setBudget(params);
}

class UpdateBudgetUseCase implements UseCase<Budget, UpdateBudgetParams> {
  UpdateBudgetUseCase(this._repository);
  final BudgetRepository _repository;

  @override
  Future<Result<Budget>> call(UpdateBudgetParams params) => _repository.updateBudget(params);
}

class DeleteBudgetUseCase implements UseCase<void, String> {
  DeleteBudgetUseCase(this._repository);
  final BudgetRepository _repository;

  @override
  Future<Result<void>> call(String id) => _repository.deleteBudget(id);
}

class GetBudgetProgressUseCase
    implements UseCase<List<BudgetProgress>, GetBudgetProgressParams> {
  GetBudgetProgressUseCase(this._repository);
  final BudgetRepository _repository;

  @override
  Future<Result<List<BudgetProgress>>> call(GetBudgetProgressParams params) =>
      _repository.getBudgetProgress(from: params.from, to: params.to);
}

class GetBudgetProgressParams {
  const GetBudgetProgressParams({this.from, this.to});
  final DateTime? from;
  final DateTime? to;
}
