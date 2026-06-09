import '../../domain/entities/budget.dart';

class BudgetModel {
  BudgetModel({
    required this.id,
    required this.userId,
    this.categoryId,
    required this.amount,
    required this.period,
    required this.startDate,
    this.category,
  });

  factory BudgetModel.fromJson(Map<String, dynamic> json) => BudgetModel(
        id: json['id'] as String,
        userId: json['userId'] as String,
        categoryId: json['categoryId'] as String?,
        amount: (json['amount'] as num).toDouble(),
        period: json['period'] == 'weekly' ? BudgetPeriod.weekly : BudgetPeriod.monthly,
        startDate: DateTime.parse(json['startDate'] as String),
        category: json['category'] != null
            ? CategoryInfoModel.fromJson(json['category'] as Map<String, dynamic>)
            : null,
      );

  final String id;
  final String userId;
  final String? categoryId;
  final double amount;
  final BudgetPeriod period;
  final DateTime startDate;
  final CategoryInfoModel? category;

  Budget toEntity() => Budget(
        id: id,
        userId: userId,
        categoryId: categoryId,
        amount: amount,
        period: period,
        startDate: startDate,
        category: category?.toEntity(),
      );
}

class CategoryInfoModel {
  CategoryInfoModel({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
  });

  factory CategoryInfoModel.fromJson(Map<String, dynamic> json) => CategoryInfoModel(
        id: json['id'] as String,
        name: json['name'] as String,
        icon: json['icon'] as String,
        color: json['color'] as String,
      );

  final String id;
  final String name;
  final String icon;
  final String color;

  CategoryInfo toEntity() => CategoryInfo(
        id: id,
        name: name,
        icon: icon,
        color: color,
      );
}

class BudgetProgressModel {
  BudgetProgressModel({
    required this.budget,
    required this.spent,
    required this.remaining,
    required this.percentUsed,
    required this.isOverBudget,
  });

  factory BudgetProgressModel.fromJson(Map<String, dynamic> json) => BudgetProgressModel(
        budget: BudgetModel.fromJson(json['budget'] as Map<String, dynamic>),
        spent: (json['spent'] as num).toDouble(),
        remaining: (json['remaining'] as num).toDouble(),
        percentUsed: (json['percentUsed'] as num).toDouble(),
        isOverBudget: json['isOverBudget'] as bool,
      );

  final BudgetModel budget;
  final double spent;
  final double remaining;
  final double percentUsed;
  final bool isOverBudget;

  BudgetProgress toEntity() => BudgetProgress(
        budget: budget.toEntity(),
        spent: spent,
        remaining: remaining,
        percentUsed: percentUsed,
        isOverBudget: isOverBudget,
      );
}
