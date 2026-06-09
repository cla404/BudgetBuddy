import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/dashboard_refresh.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/widgets/expense_widgets.dart';
import '../../../budgets/presentation/providers/budgets_notifier.dart';
import '../providers/expenses_notifier.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    final expensesState = ref.watch(expensesNotifierProvider);
    final budgetsState = ref.watch(budgetsNotifierProvider);
    final currency = NumberFormat.currency(symbol: '\$');
    final today = DateFormat('EEEE, MMM d').format(DateTime.now());

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => refreshHomeDashboard(ref.read, silent: false),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
        children: [
          AppCard(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.primary, AppColors.primaryDark, AppColors.primaryDeep],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.today_rounded, color: Colors.white, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Today's Spending",
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.9),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            today,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.7),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  currency.format(expensesState.todayTotal),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 36,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${expensesState.todayExpenses.length} transaction${expensesState.todayExpenses.length == 1 ? '' : 's'} today',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.75), fontSize: 13),
                ),
              ],
            ),
          ),
          if (budgetsState.progress.isNotEmpty) ...[
            const SizedBox(height: 24),
            const SectionHeader(title: 'Budget Progress'),
            ...budgetsState.progress.map(
              (p) => BudgetProgressCard(
                label: p.budget.category?.name ?? 'Overall Budget',
                spent: p.spent,
                limit: p.budget.amount,
                percentUsed: p.percentUsed,
                isOverBudget: p.isOverBudget,
              ),
            ),
          ],
          const SizedBox(height: 24),
          SectionHeader(
            title: 'Recent Expenses',
            actionLabel: 'See all',
            onAction: () => context.push('/history'),
          ),
          if (expensesState.isLoadingToday)
            const LoadingState()
          else if (expensesState.todayExpenses.isEmpty)
            const EmptyState(
              icon: Icons.receipt_long_rounded,
              title: 'No expenses today',
              subtitle: 'Tap the + button to log your first expense.',
            )
          else
            ...expensesState.todayExpenses.take(5).map(
                  (e) => ExpenseListTile(
                    expense: e,
                    onTap: () async {
                      await context.push('/expenses/edit', extra: e);
                      if (context.mounted) {
                        await refreshHomeDashboard(ref.read, silent: true);
                      }
                    },
                  ),
                ),
        ],
      ),
    );
  }
}
