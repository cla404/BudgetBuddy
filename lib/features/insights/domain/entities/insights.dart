import 'package:equatable/equatable.dart';

enum InsightsPeriod { week, month }

class CategoryBreakdown extends Equatable {
  const CategoryBreakdown({
    required this.categoryId,
    required this.name,
    required this.amount,
    required this.percent,
    required this.color,
  });

  final String categoryId;
  final String name;
  final double amount;
  final double percent;
  final String color;

  @override
  List<Object?> get props => [categoryId, name, amount, percent, color];
}

class DailyTrendPoint extends Equatable {
  const DailyTrendPoint({required this.date, required this.total});
  final String date;
  final double total;

  @override
  List<Object?> get props => [date, total];
}

class BudgetAlert extends Equatable {
  const BudgetAlert({
    required this.categoryId,
    required this.category,
    required this.spent,
    required this.limit,
    required this.isOverBudget,
  });

  final String? categoryId;
  final String category;
  final double spent;
  final double limit;
  final bool isOverBudget;

  @override
  List<Object?> get props => [categoryId, category, spent, limit, isOverBudget];
}

class InsightsSummary extends Equatable {
  const InsightsSummary({
    required this.period,
    required this.periodTotal,
    required this.previousPeriodTotal,
    required this.changePercent,
    required this.categoryBreakdown,
    required this.dailyTrend,
    required this.budgetAlerts,
    this.topCategory,
    required this.averageDailySpend,
    required this.narrativeInsights,
  });

  final InsightsPeriod period;
  final double periodTotal;
  final double previousPeriodTotal;
  final double changePercent;
  final List<CategoryBreakdown> categoryBreakdown;
  final List<DailyTrendPoint> dailyTrend;
  final List<BudgetAlert> budgetAlerts;
  final CategoryBreakdown? topCategory;
  final double averageDailySpend;
  final List<String> narrativeInsights;

  @override
  List<Object?> get props => [
        period,
        periodTotal,
        previousPeriodTotal,
        changePercent,
        categoryBreakdown,
        dailyTrend,
        budgetAlerts,
        topCategory,
        averageDailySpend,
        narrativeInsights,
      ];
}
