import 'package:equatable/equatable.dart';

enum BudgetPeriod { weekly, monthly }

class Budget extends Equatable {
  const Budget({
    required this.id,
    required this.userId,
    this.categoryId,
    required this.amount,
    required this.period,
    required this.startDate,
    this.category,
  });

  final String id;
  final String userId;
  final String? categoryId;
  final double amount;
  final BudgetPeriod period;
  final DateTime startDate;
  final CategoryInfo? category;

  @override
  List<Object?> get props => [id, userId, categoryId, amount, period, startDate, category];
}

class CategoryInfo extends Equatable {
  const CategoryInfo({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
  });

  final String id;
  final String name;
  final String icon;
  final String color;

  @override
  List<Object?> get props => [id, name, icon, color];
}

class BudgetProgress extends Equatable {
  const BudgetProgress({
    required this.budget,
    required this.spent,
    required this.remaining,
    required this.percentUsed,
    required this.isOverBudget,
  });

  final Budget budget;
  final double spent;
  final double remaining;
  final double percentUsed;
  final bool isOverBudget;

  @override
  List<Object?> get props => [budget, spent, remaining, percentUsed, isOverBudget];
}

class SetBudgetParams {
  const SetBudgetParams({
    this.categoryId,
    required this.amount,
    required this.period,
    required this.startDate,
  });

  final String? categoryId;
  final double amount;
  final BudgetPeriod period;
  final DateTime startDate;
}

class UpdateBudgetParams {
  const UpdateBudgetParams({
    required this.id,
    this.categoryId,
    required this.amount,
    required this.period,
    required this.startDate,
  });

  final String id;
  final String? categoryId;
  final double amount;
  final BudgetPeriod period;
  final DateTime startDate;
}
