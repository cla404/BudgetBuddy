import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/dashboard_refresh.dart';
import '../../domain/entities/expense.dart';

class ExpensesState {
  const ExpensesState({
    this.todayExpenses = const [],
    this.historyExpenses = const [],
    this.categories = const [],
    this.isLoadingToday = false,
    this.isLoadingHistory = false,
    this.error,
  });

  final List<Expense> todayExpenses;
  final List<Expense> historyExpenses;
  final List<Category> categories;
  final bool isLoadingToday;
  final bool isLoadingHistory;
  final String? error;

  double get todayTotal => todayExpenses.fold(0, (sum, e) => sum + e.amount);

  ExpensesState copyWith({
    List<Expense>? todayExpenses,
    List<Expense>? historyExpenses,
    List<Category>? categories,
    bool? isLoadingToday,
    bool? isLoadingHistory,
    String? error,
  }) {
    return ExpensesState(
      todayExpenses: todayExpenses ?? this.todayExpenses,
      historyExpenses: historyExpenses ?? this.historyExpenses,
      categories: categories ?? this.categories,
      isLoadingToday: isLoadingToday ?? this.isLoadingToday,
      isLoadingHistory: isLoadingHistory ?? this.isLoadingHistory,
      error: error,
    );
  }
}

class ExpensesNotifier extends StateNotifier<ExpensesState> {
  ExpensesNotifier(this._ref) : super(const ExpensesState());

  final Ref _ref;
  int _todayRequestId = 0;
  int _historyRequestId = 0;

  Future<void> loadTodayExpenses({bool silent = false}) async {
    final requestId = ++_todayRequestId;
    if (!silent) state = state.copyWith(isLoadingToday: true, error: null);

    final now = DateTime.now();
    final getExpenses = _ref.read(getExpensesUseCaseProvider);
    final result = await getExpenses(GetExpensesParams(date: now));

    if (requestId != _todayRequestId) return;

    result.fold(
      (failure) => state = state.copyWith(isLoadingToday: false, error: failure.message),
      (expenses) => state = state.copyWith(
        todayExpenses: expenses,
        isLoadingToday: false,
        error: null,
      ),
    );
  }

  Future<void> loadExpensesInRange(DateTime from, DateTime to) async {
    final requestId = ++_historyRequestId;
    state = state.copyWith(isLoadingHistory: true, error: null);

    final getExpenses = _ref.read(getExpensesUseCaseProvider);
    final result = await getExpenses(GetExpensesParams(from: from, to: to));

    if (requestId != _historyRequestId) return;

    result.fold(
      (failure) => state = state.copyWith(isLoadingHistory: false, error: failure.message),
      (expenses) => state = state.copyWith(
        historyExpenses: expenses,
        isLoadingHistory: false,
        error: null,
      ),
    );
  }

  Future<void> loadCategories() async {
    final getCategories = _ref.read(getCategoriesUseCaseProvider);
    final result = await getCategories(const NoParams());

    result.fold(
      (failure) => state = state.copyWith(error: failure.message),
      (categories) => state = state.copyWith(
        categories: categories.where((c) => c.name.toLowerCase() != 'other').toList(),
      ),
    );
  }

  Future<Category?> createCategory(CreateCategoryParams params) async {
    final create = _ref.read(createCategoryUseCaseProvider);
    final result = await create(params);

    return result.fold(
      (failure) {
        state = state.copyWith(error: failure.message);
        return null;
      },
      (category) {
        state = state.copyWith(
          categories: [...state.categories, category],
          error: null,
        );
        return category;
      },
    );
  }

  Future<bool> deleteCategory(String id) async {
    final delete = _ref.read(deleteCategoryUseCaseProvider);
    final result = await delete(id);

    return result.fold(
      (failure) {
        state = state.copyWith(error: failure.message);
        return false;
      },
      (_) {
        state = state.copyWith(
          categories: state.categories.where((c) => c.id != id).toList(),
          error: null,
        );
        return true;
      },
    );
  }

  Future<bool> createExpense(CreateExpenseParams params) async {
    state = state.copyWith(isLoadingToday: true, error: null);
    final create = _ref.read(createExpenseUseCaseProvider);
    final result = await create(params);

    return result.fold(
      (failure) {
        state = state.copyWith(isLoadingToday: false, error: failure.message);
        return false;
      },
      (_) async {
        await refreshAllDashboards(_ref.read, silent: true);
        state = state.copyWith(isLoadingToday: false);
        return true;
      },
    );
  }

  Future<bool> updateExpense(UpdateExpenseParams params) async {
    state = state.copyWith(isLoadingToday: true, error: null);
    final update = _ref.read(updateExpenseUseCaseProvider);
    final result = await update(params);

    return result.fold(
      (failure) {
        state = state.copyWith(isLoadingToday: false, error: failure.message);
        return false;
      },
      (_) async {
        await refreshAllDashboards(_ref.read, silent: true);
        state = state.copyWith(isLoadingToday: false);
        return true;
      },
    );
  }

  Future<bool> deleteExpense(String id) async {
    final delete = _ref.read(deleteExpenseUseCaseProvider);
    final result = await delete(id);

    return result.fold(
      (failure) {
        state = state.copyWith(error: failure.message);
        return false;
      },
      (_) async {
        await refreshAllDashboards(_ref.read, silent: true);
        return true;
      },
    );
  }
}

final expensesNotifierProvider =
    StateNotifierProvider<ExpensesNotifier, ExpensesState>((ref) {
  return ExpensesNotifier(ref);
});
