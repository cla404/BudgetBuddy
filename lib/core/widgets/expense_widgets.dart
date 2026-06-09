import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../features/expenses/domain/entities/expense.dart';
import '../theme/app_theme.dart';
import '../utils/category_utils.dart';
import 'app_widgets.dart';

class ExpenseListTile extends StatelessWidget {
  const ExpenseListTile({
    super.key,
    required this.expense,
    this.onTap,
    this.margin = const EdgeInsets.only(bottom: 10),
  });

  final Expense expense;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(symbol: '\$');
    final category = expense.category;
    final color = categoryColor(category?.color);

    return AppCard(
      margin: margin,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(categoryIcon(category?.icon), color: color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  category?.name ?? 'Expense',
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                ),
                if (expense.description != null && expense.description!.isNotEmpty)
                  Text(
                    expense.description!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: context.textSecondary, fontSize: 13),
                  ),
              ],
            ),
          ),
          Text(
            currency.format(expense.amount),
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
          ),
        ],
      ),
    );
  }
}

class BudgetProgressCard extends StatelessWidget {
  const BudgetProgressCard({
    super.key,
    required this.label,
    required this.spent,
    required this.limit,
    required this.percentUsed,
    required this.isOverBudget,
    this.margin = const EdgeInsets.only(bottom: 10),
  });

  final String label;
  final double spent;
  final double limit;
  final double percentUsed;
  final bool isOverBudget;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(symbol: '\$');
    final color = isOverBudget ? const Color(0xFFEF4444) : AppColors.primary;

    return AppCard(
      margin: margin,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${percentUsed.toStringAsFixed(0)}%',
                  style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${currency.format(spent)} of ${currency.format(limit)}',
            style: TextStyle(color: context.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: (percentUsed / 100).clamp(0, 1),
              minHeight: 8,
              backgroundColor: context.subtleFillColor,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
