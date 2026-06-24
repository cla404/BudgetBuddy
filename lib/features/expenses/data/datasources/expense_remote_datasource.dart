import 'package:dio/dio.dart';
import 'package:intl/intl.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/expense.dart';
import '../models/expense_model.dart';

class ExpenseRemoteDataSource {
  ExpenseRemoteDataSource(this._apiClient);
  final ApiClient _apiClient;
  final _dateFormat = DateFormat('yyyy-MM-dd');

  Dio get _dio => _apiClient.dio;

  Future<List<ExpenseModel>> getExpenses(GetExpensesParams params) async {
    try {
      final queryParams = <String, String>{};
      if (params.date != null) {
        queryParams['date'] = _dateFormat.format(params.date!);
      }
      if (params.from != null) {
        queryParams['from'] = _dateFormat.format(params.from!);
      }
      if (params.to != null) {
        queryParams['to'] = _dateFormat.format(params.to!);
      }

      final response = await _dio.get('/expenses', queryParameters: queryParams);
      final list = response.data as List<dynamic>;
      return list.map((e) => ExpenseModel.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<ExpenseModel> createExpense(CreateExpenseParams params) async {
    try {
      final data = <String, dynamic>{
        'categoryId': params.categoryId,
        'amount': params.amount,
        'expenseDate': _dateFormat.format(params.expenseDate),
      };
      if (params.description != null) data['description'] = params.description;

      final response = await _dio.post('/expenses', data: data);
      return ExpenseModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<ExpenseModel> updateExpense(UpdateExpenseParams params) async {
    try {
      final data = <String, dynamic>{};
      if (params.categoryId != null) data['categoryId'] = params.categoryId;
      if (params.amount != null) data['amount'] = params.amount;
      if (params.description != null) data['description'] = params.description;
      if (params.expenseDate != null) {
        data['expenseDate'] = _dateFormat.format(params.expenseDate!);
      }

      final response = await _dio.put('/expenses/${params.id}', data: data);
      return ExpenseModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<void> deleteExpense(String id) async {
    try {
      await _dio.delete('/expenses/$id');
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<List<CategoryModel>> getCategories() async {
    try {
      final response = await _dio.get('/categories');
      final list = response.data as List<dynamic>;
      return list.map((e) => CategoryModel.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<CategoryModel> createCategory(CreateCategoryParams params) async {
    try {
      final data = <String, dynamic>{'name': params.name};
      if (params.icon != null) data['icon'] = params.icon;
      if (params.color != null) data['color'] = params.color;

      final response = await _dio.post('/categories', data: data);
      return CategoryModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<void> deleteCategory(String id) async {
    try {
      await _dio.delete('/categories/$id');
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Exception _handleDioError(DioException e) {
    final message = e.response?.data is Map
        ? (e.response!.data as Map)['error']?.toString() ?? 'Request failed'
        : e.message ?? 'Request failed';

    if (e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout) {
      return NetworkException();
    }

    if (e.response?.statusCode == 401) {
      return AuthException(message);
    }

    return ServerException(message, statusCode: e.response?.statusCode);
  }
}
