import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/dashboard_refresh.dart';
import '../../domain/entities/budget.dart';
import '../../domain/usecases/budget_usecases.dart';

class BudgetsState {
  const BudgetsState({
    this.budgets = const [],
    this.progress = const [],
    this.isLoading = false,
    this.error,
  });

  final List<Budget> budgets;
  final List<BudgetProgress> progress;
  final bool isLoading;
  final String? error;

  BudgetsState copyWith({
    List<Budget>? budgets,
    List<BudgetProgress>? progress,
    bool? isLoading,
    String? error,
  }) {
    return BudgetsState(
      budgets: budgets ?? this.budgets,
      progress: progress ?? this.progress,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class BudgetsNotifier extends StateNotifier<BudgetsState> {
  BudgetsNotifier(this._ref) : super(const BudgetsState());

  final Ref _ref;

  Future<void> loadBudgets({bool silent = false}) async {
    if (!silent) state = state.copyWith(isLoading: true, error: null);
    final getBudgets = _ref.read(getBudgetsUseCaseProvider);
    final result = await getBudgets(const NoParams());

    result.fold(
      (failure) => state = state.copyWith(
        isLoading: silent ? state.isLoading : false,
        error: failure.message,
      ),
      (budgets) => state = state.copyWith(
        budgets: budgets,
        isLoading: silent ? state.isLoading : false,
      ),
    );
  }

  Future<void> loadProgress() async {
    final now = DateTime.now();
    final from = DateTime(now.year, now.month, 1);
    final getProgress = _ref.read(getBudgetProgressUseCaseProvider);
    final result = await getProgress(GetBudgetProgressParams(from: from, to: now));

    result.fold(
      (failure) => state = state.copyWith(error: failure.message),
      (progress) => state = state.copyWith(progress: progress),
    );
  }

  Future<bool> setBudget(SetBudgetParams params) async {
    state = state.copyWith(isLoading: true, error: null);
    final setBudget = _ref.read(setBudgetUseCaseProvider);
    final result = await setBudget(params);

    return result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, error: failure.message);
        return false;
      },
      (_) async {
        await loadBudgets();
        await loadProgress();
        await refreshInsightsDashboard(_ref.read, silent: true);
        state = state.copyWith(isLoading: false);
        return true;
      },
    );
  }

  Future<bool> updateBudget(UpdateBudgetParams params) async {
    state = state.copyWith(isLoading: true, error: null);
    final updateBudget = _ref.read(updateBudgetUseCaseProvider);
    final result = await updateBudget(params);

    return result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, error: failure.message);
        return false;
      },
      (_) async {
        await loadBudgets();
        await loadProgress();
        await refreshInsightsDashboard(_ref.read, silent: true);
        state = state.copyWith(isLoading: false);
        return true;
      },
    );
  }

  Future<bool> deleteBudget(String id) async {
    state = state.copyWith(isLoading: true, error: null);
    final deleteBudget = _ref.read(deleteBudgetUseCaseProvider);
    final result = await deleteBudget(id);

    return result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, error: failure.message);
        return false;
      },
      (_) async {
        await loadBudgets();
        await loadProgress();
        await refreshInsightsDashboard(_ref.read, silent: true);
        state = state.copyWith(isLoading: false);
        return true;
      },
    );
  }
}

final budgetsNotifierProvider =
    StateNotifierProvider<BudgetsNotifier, BudgetsState>((ref) {
  return BudgetsNotifier(ref);
});
