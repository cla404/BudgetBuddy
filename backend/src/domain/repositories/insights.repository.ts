import type { InsightsPeriod, InsightsSummary } from '../entities/insights.entity.js';

export interface InsightsRepository {
  getSummary(userId: string, period: InsightsPeriod): Promise<InsightsSummary>;
}
