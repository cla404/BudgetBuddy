import 'package:dio/dio.dart';
import 'package:intl/intl.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/budget.dart';
import '../models/budget_model.dart';

class BudgetRemoteDataSource {
  BudgetRemoteDataSource(this._apiClient);
  final ApiClient _apiClient;
  final _dateFormat = DateFormat('yyyy-MM-dd');

  Dio get _dio => _apiClient.dio;

  Future<List<BudgetModel>> getBudgets() async {
    try {
      final response = await _dio.get('/budgets');
      final list = response.data as List<dynamic>;
      return list.map((e) => BudgetModel.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<BudgetModel> setBudget(SetBudgetParams params) async {
    try {
      final response = await _dio.post('/budgets', data: {
        'categoryId': params.categoryId,
        'amount': params.amount,
        'period': params.period == BudgetPeriod.weekly ? 'weekly' : 'monthly',
        'startDate': _dateFormat.format(params.startDate),
      });
      return BudgetModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<BudgetModel> updateBudget(UpdateBudgetParams params) async {
    try {
      final response = await _dio.put('/budgets/${params.id}', data: {
        'categoryId': params.categoryId,
        'amount': params.amount,
        'period': params.period == BudgetPeriod.weekly ? 'weekly' : 'monthly',
        'startDate': _dateFormat.format(params.startDate),
      });
      return BudgetModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<void> deleteBudget(String id) async {
    try {
      await _dio.delete('/budgets/$id');
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<List<BudgetProgressModel>> getBudgetProgress({
    DateTime? from,
    DateTime? to,
  }) async {
    try {
      final queryParams = <String, String>{};
      if (from != null) queryParams['from'] = _dateFormat.format(from);
      if (to != null) queryParams['to'] = _dateFormat.format(to);

      final response = await _dio.get('/budgets/progress', queryParameters: queryParams);
      final list = response.data as List<dynamic>;
      return list
          .map((e) => BudgetProgressModel.fromJson(e as Map<String, dynamic>))
          .toList();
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

    return ServerException(message, statusCode: e.response?.statusCode);
  }
}
