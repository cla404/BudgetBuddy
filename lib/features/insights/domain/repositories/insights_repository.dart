import '../../../../core/utils/either.dart';
import '../entities/insights.dart';

abstract class InsightsRepository {
  Future<Result<InsightsSummary>> getInsights(InsightsPeriod period);
}
