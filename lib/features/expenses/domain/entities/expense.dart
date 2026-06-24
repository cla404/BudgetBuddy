import 'package:equatable/equatable.dart';

class Category extends Equatable {
  const Category({
    required this.id,
    this.userId,
    required this.name,
    required this.icon,
    required this.color,
  });

  final String id;
  final String? userId;
  final String name;
  final String icon;
  final String color;

  @override
  List<Object?> get props => [id, userId, name, icon, color];
}

class Expense extends Equatable {
  const Expense({
    required this.id,
    required this.userId,
    required this.categoryId,
    required this.amount,
    this.description,
    required this.expenseDate,
    required this.createdAt,
    this.category,
  });

  final String id;
  final String userId;
  final String categoryId;
  final double amount;
  final String? description;
  final DateTime expenseDate;
  final DateTime createdAt;
  final Category? category;

  @override
  List<Object?> get props => [
        id,
        userId,
        categoryId,
        amount,
        description,
        expenseDate,
        createdAt,
        category,
      ];
}

class CreateExpenseParams {
  const CreateExpenseParams({
    required this.categoryId,
    required this.amount,
    this.description,
    required this.expenseDate,
  });

  final String categoryId;
  final double amount;
  final String? description;
  final DateTime expenseDate;
}

class UpdateExpenseParams {
  const UpdateExpenseParams({
    required this.id,
    this.categoryId,
    this.amount,
    this.description,
    this.expenseDate,
  });

  final String id;
  final String? categoryId;
  final double? amount;
  final String? description;
  final DateTime? expenseDate;
}

class GetExpensesParams {
  const GetExpensesParams({this.date, this.from, this.to});
  final DateTime? date;
  final DateTime? from;
  final DateTime? to;
}

class CreateCategoryParams {
  const CreateCategoryParams({
    required this.name,
    this.icon,
    this.color,
  });

  final String name;
  final String? icon;
  final String? color;
}
