import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/insights.dart';
import '../models/insights_model.dart';

class InsightsRemoteDataSource {
  InsightsRemoteDataSource(this._apiClient);
  final ApiClient _apiClient;

  Dio get _dio => _apiClient.dio;

  Future<InsightsModel> getInsights(InsightsPeriod period) async {
    try {
      final response = await _dio.get('/insights', queryParameters: {
        'period': period == InsightsPeriod.month ? 'month' : 'week',
      });
      return InsightsModel.fromJson(response.data as Map<String, dynamic>);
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
