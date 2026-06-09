import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/either.dart';
import '../entities/insights.dart';
import '../repositories/insights_repository.dart';

class GetInsightsUseCase implements UseCase<InsightsSummary, InsightsPeriod> {
  GetInsightsUseCase(this._repository);
  final InsightsRepository _repository;

  @override
  Future<Result<InsightsSummary>> call(InsightsPeriod params) =>
      _repository.getInsights(params);
}
