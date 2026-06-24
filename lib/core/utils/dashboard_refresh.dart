import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/budgets/presentation/providers/budgets_notifier.dart';
import '../../features/expenses/presentation/providers/expenses_notifier.dart';
import '../../features/insights/domain/entities/insights.dart';
import '../../features/insights/presentation/providers/insights_notifier.dart';

typedef RefReader = T Function<T>(ProviderListenable<T> provider);

Future<void> refreshHomeDashboard(RefReader read, {bool silent = true}) async {
  await Future.wait([
    read(expensesNotifierProvider.notifier).loadTodayExpenses(silent: silent),
    read(budgetsNotifierProvider.notifier).loadProgress(),
  ]);
}

Future<void> refreshInsightsDashboard(
  RefReader read, {
  bool silent = true,
  InsightsPeriod? period,
}) async {
  await read(insightsNotifierProvider.notifier).loadInsights(silent: silent, period: period);
}

Future<void> refreshBudgetsDashboard(RefReader read, {bool silent = true}) async {
  await Future.wait([
    read(budgetsNotifierProvider.notifier).loadBudgets(silent: silent),
    read(expensesNotifierProvider.notifier).loadCategories(),
  ]);
}

Future<void> refreshAllDashboards(RefReader read, {bool silent = true}) async {
  await Future.wait([
    refreshHomeDashboard(read, silent: silent),
    refreshInsightsDashboard(read, silent: silent),
  ]);
}
