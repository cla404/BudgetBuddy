import type { InsightsPeriod, InsightsSummary } from '../../entities/insights.entity.js';
import type { InsightsRepository } from '../../repositories/insights.repository.js';
import type { AiInsightsService } from '../../services/ai-insights.service.js';

export class GetInsightsUseCase {
  constructor(
    private insightsRepo: InsightsRepository,
    private aiInsightsService: AiInsightsService,
  ) {}

  async execute(userId: string, period: InsightsPeriod): Promise<InsightsSummary> {
    const summary = await this.insightsRepo.getSummary(userId, period);
    const narrativeInsights = await this.aiInsightsService.generateNarrative(summary);
    return { ...summary, narrativeInsights };
  }
}
