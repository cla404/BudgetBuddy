import '../../domain/entities/expense.dart';

class CategoryModel {
  CategoryModel({
    required this.id,
    this.userId,
    required this.name,
    required this.icon,
    required this.color,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) => CategoryModel(
        id: json['id'] as String,
        userId: json['userId'] as String?,
        name: json['name'] as String,
        icon: json['icon'] as String,
        color: json['color'] as String,
      );

  final String id;
  final String? userId;
  final String name;
  final String icon;
  final String color;

  Category toEntity() => Category(
        id: id,
        userId: userId,
        name: name,
        icon: icon,
        color: color,
      );
}

class ExpenseModel {
  ExpenseModel({
    required this.id,
    required this.userId,
    required this.categoryId,
    required this.amount,
    this.description,
    required this.expenseDate,
    required this.createdAt,
    this.category,
  });

  factory ExpenseModel.fromJson(Map<String, dynamic> json) => ExpenseModel(
        id: json['id'] as String,
        userId: json['userId'] as String,
        categoryId: json['categoryId'] as String,
        amount: (json['amount'] as num).toDouble(),
        description: json['description'] as String?,
        expenseDate: DateTime.parse(json['expenseDate'] as String),
        createdAt: DateTime.parse(json['createdAt'] as String),
        category: json['category'] != null
            ? CategoryModel.fromJson(json['category'] as Map<String, dynamic>)
            : null,
      );

  final String id;
  final String userId;
  final String categoryId;
  final double amount;
  final String? description;
  final DateTime expenseDate;
  final DateTime createdAt;
  final CategoryModel? category;

  Expense toEntity() => Expense(
        id: id,
        userId: userId,
        categoryId: categoryId,
        amount: amount,
        description: description,
        expenseDate: expenseDate,
        createdAt: createdAt,
        category: category?.toEntity(),
      );
}
