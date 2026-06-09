import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_snackbar.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/widgets/expense_widgets.dart';
import '../../domain/entities/expense.dart';
import '../providers/expenses_notifier.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(_loadHistory);
  }

  Future<void> _loadHistory() async {
    final now = DateTime.now();
    final from = now.subtract(const Duration(days: 30));
    await ref.read(expensesNotifierProvider.notifier).loadExpensesInRange(from, now);
  }

  Map<String, List<Expense>> _groupByDate(List<Expense> expenses) {
    final grouped = <String, List<Expense>>{};
    for (final expense in expenses) {
      final key = DateFormat('yyyy-MM-dd').format(expense.expenseDate);
      grouped.putIfAbsent(key, () => []).add(expense);
    }
    return grouped;
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(expensesNotifierProvider);
    final currency = NumberFormat.currency(symbol: '\$');
    final grouped = _groupByDate(state.historyExpenses);
    final sortedKeys = grouped.keys.toList()..sort((a, b) => b.compareTo(a));

    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: state.isLoadingHistory
          ? const LoadingState()
          : state.historyExpenses.isEmpty
              ? ListView(
                  padding: const EdgeInsets.all(20),
                  children: const [
                    EmptyState(
                      icon: Icons.history_rounded,
                      title: 'No expenses yet',
                      subtitle: 'Your last 30 days of spending will appear here.',
                    ),
                  ],
                )
              : RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: _loadHistory,
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    itemCount: sortedKeys.length,
                    itemBuilder: (context, index) {
                      final dateKey = sortedKeys[index];
                      final dayExpenses = grouped[dateKey]!;
                      final dayTotal = dayExpenses.fold(0.0, (s, e) => s + e.amount);
                      final date = DateTime.parse(dateKey);

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 8, bottom: 12),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    DateFormat('EEEE, MMM d').format(date),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    currency.format(dayTotal),
                                    style: const TextStyle(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          ...dayExpenses.map((expense) {
                            return Dismissible(
                              key: Key(expense.id),
                              direction: DismissDirection.endToStart,
                              background: Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEF4444),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.only(right: 24),
                                child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
                              ),
                              confirmDismiss: (_) async {
                                return await showDialog<bool>(
                                      context: context,
                                      builder: (ctx) => AlertDialog(
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(20),
                                        ),
                                        title: const Text('Delete expense?'),
                                        content: const Text(
                                          'This action cannot be undone.',
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () => Navigator.pop(ctx, false),
                                            child: const Text('Cancel'),
                                          ),
                                          FilledButton(
                                            onPressed: () => Navigator.pop(ctx, true),
                                            style: FilledButton.styleFrom(
                                              backgroundColor: const Color(0xFFEF4444),
                                            ),
                                            child: const Text('Delete'),
                                          ),
                                        ],
                                      ),
                                    ) ??
                                    false;
                              },
                              onDismissed: (_) async {
                                final deleted = await ref
                                    .read(expensesNotifierProvider.notifier)
                                    .deleteExpense(expense.id);
                                if (!context.mounted) return;
                                if (deleted) {
                                  AppSnackbar.success(
                                    context,
                                    title: 'Expense deleted',
                                    message: 'The expense was removed from your history.',
                                  );
                                } else {
                                  await ref
                                      .read(expensesNotifierProvider.notifier)
                                      .loadExpensesInRange(
                                        DateTime.now().subtract(const Duration(days: 30)),
                                        DateTime.now(),
                                      );
                                  if (!context.mounted) return;
                                  final error = ref.read(expensesNotifierProvider).error;
                                  AppSnackbar.failure(
                                    context,
                                    title: 'Delete failed',
                                    message: error ?? 'Could not delete this expense.',
                                  );
                                }
                              },
                              child: ExpenseListTile(
                                expense: expense,
                                onTap: () => context.push('/expenses/edit', extra: expense),
                              ),
                            );
                          }),
                        ],
                      );
                    },
                  ),
                ),
    );
  }
}
