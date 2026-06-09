import type { InsightsSummary } from '../entities/insights.entity.js';

export interface AiInsightsService {
  generateNarrative(summary: InsightsSummary): Promise<string[]>;
}
