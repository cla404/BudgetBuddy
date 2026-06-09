import '../../domain/entities/insights.dart';

class InsightsModel {
  InsightsModel({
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

  factory InsightsModel.fromJson(Map<String, dynamic> json) {
    return InsightsModel(
      period: json['period'] == 'month' ? InsightsPeriod.month : InsightsPeriod.week,
      periodTotal: (json['periodTotal'] as num).toDouble(),
      previousPeriodTotal: (json['previousPeriodTotal'] as num).toDouble(),
      changePercent: (json['changePercent'] as num).toDouble(),
      categoryBreakdown: (json['categoryBreakdown'] as List<dynamic>)
          .map((e) => CategoryBreakdownModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      dailyTrend: (json['dailyTrend'] as List<dynamic>)
          .map((e) => DailyTrendPointModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      budgetAlerts: (json['budgetAlerts'] as List<dynamic>)
          .map((e) => BudgetAlertModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      topCategory: json['topCategory'] != null
          ? CategoryBreakdownModel.fromJson(json['topCategory'] as Map<String, dynamic>)
          : null,
      averageDailySpend: (json['averageDailySpend'] as num).toDouble(),
      narrativeInsights: (json['narrativeInsights'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
    );
  }

  final InsightsPeriod period;
  final double periodTotal;
  final double previousPeriodTotal;
  final double changePercent;
  final List<CategoryBreakdownModel> categoryBreakdown;
  final List<DailyTrendPointModel> dailyTrend;
  final List<BudgetAlertModel> budgetAlerts;
  final CategoryBreakdownModel? topCategory;
  final double averageDailySpend;
  final List<String> narrativeInsights;

  InsightsSummary toEntity() => InsightsSummary(
        period: period,
        periodTotal: periodTotal,
        previousPeriodTotal: previousPeriodTotal,
        changePercent: changePercent,
        categoryBreakdown: categoryBreakdown.map((c) => c.toEntity()).toList(),
        dailyTrend: dailyTrend.map((d) => d.toEntity()).toList(),
        budgetAlerts: budgetAlerts.map((b) => b.toEntity()).toList(),
        topCategory: topCategory?.toEntity(),
        averageDailySpend: averageDailySpend,
        narrativeInsights: narrativeInsights,
      );
}

class CategoryBreakdownModel {
  CategoryBreakdownModel({
    required this.categoryId,
    required this.name,
    required this.amount,
    required this.percent,
    required this.color,
  });

  factory CategoryBreakdownModel.fromJson(Map<String, dynamic> json) =>
      CategoryBreakdownModel(
        categoryId: json['categoryId'] as String,
        name: json['name'] as String,
        amount: (json['amount'] as num).toDouble(),
        percent: (json['percent'] as num).toDouble(),
        color: json['color'] as String,
      );

  final String categoryId;
  final String name;
  final double amount;
  final double percent;
  final String color;

  CategoryBreakdown toEntity() => CategoryBreakdown(
        categoryId: categoryId,
        name: name,
        amount: amount,
        percent: percent,
        color: color,
      );
}

class DailyTrendPointModel {
  DailyTrendPointModel({required this.date, required this.total});

  factory DailyTrendPointModel.fromJson(Map<String, dynamic> json) =>
      DailyTrendPointModel(
        date: json['date'] as String,
        total: (json['total'] as num).toDouble(),
      );

  final String date;
  final double total;

  DailyTrendPoint toEntity() => DailyTrendPoint(date: date, total: total);
}

class BudgetAlertModel {
  BudgetAlertModel({
    required this.categoryId,
    required this.category,
    required this.spent,
    required this.limit,
    required this.isOverBudget,
  });

  factory BudgetAlertModel.fromJson(Map<String, dynamic> json) => BudgetAlertModel(
        categoryId: json['categoryId'] as String?,
        category: json['category'] as String,
        spent: (json['spent'] as num).toDouble(),
        limit: (json['limit'] as num).toDouble(),
        isOverBudget: json['isOverBudget'] as bool,
      );

  final String? categoryId;
  final String category;
  final double spent;
  final double limit;
  final bool isOverBudget;

  BudgetAlert toEntity() => BudgetAlert(
        categoryId: categoryId,
        category: category,
        spent: spent,
        limit: limit,
        isOverBudget: isOverBudget,
      );
}
