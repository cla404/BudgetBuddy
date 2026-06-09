import OpenAI from 'openai';
import type { InsightsSummary } from '../../domain/entities/insights.entity.js';
import type { AiInsightsService } from '../../domain/services/ai-insights.service.js';

interface CacheEntry {
  insights: string[];
  expiresAt: number;
}

export class OpenAiInsightsService implements AiInsightsService {
  private client: OpenAI | null = null;
  private cache = new Map<string, CacheEntry>();
  private readonly ttlMs = 60 * 60 * 1000;

  private getClient(): OpenAI | null {
    const baseURL = process.env.OPENAI_BASE_URL;
    const apiKey = process.env.OPENAI_API_KEY || (baseURL ? 'ollama' : undefined);
    if (!apiKey) return null;

    if (!this.client) {
      this.client = new OpenAI({
        apiKey,
        ...(baseURL ? { baseURL } : {}),
      });
    }
    return this.client;
  }

  private getModel(): string {
    return process.env.OPENAI_MODEL ?? 'gpt-4o-mini';
  }

  async generateNarrative(summary: InsightsSummary): Promise<string[]> {
    const cacheKey = `${summary.period}-${summary.periodTotal}-${summary.changePercent}`;
    const cached = this.cache.get(cacheKey);
    if (cached && cached.expiresAt > Date.now()) {
      return cached.insights;
    }

    const client = this.getClient();
    if (!client) {
      return this.generateFallbackInsights(summary);
    }

    try {
      const prompt = `You are a personal finance assistant. Based on this spending summary, provide 3-5 concise, actionable insights as bullet points. Be specific with numbers and percentages. Do not use markdown.

Period: ${summary.period}
Total spent: $${summary.periodTotal.toFixed(2)}
Previous period: $${summary.previousPeriodTotal.toFixed(2)} (${summary.changePercent}% change)
Average daily spend: $${summary.averageDailySpend.toFixed(2)}
Top categories: ${summary.categoryBreakdown.map((c) => `${c.name}: $${c.amount.toFixed(2)} (${c.percent}%)`).join(', ') || 'none'}
Budget alerts: ${summary.budgetAlerts.filter((b) => b.isOverBudget).map((b) => `${b.category} over by $${(b.spent - b.limit).toFixed(2)}`).join(', ') || 'none'}
${summary.biggestExpense ? `Biggest expense: $${summary.biggestExpense.amount.toFixed(2)} on ${summary.biggestExpense.category}` : ''}`;

      const response = await client.chat.completions.create({
        model: this.getModel(),
        messages: [
          {
            role: 'system',
            content:
              'You are a helpful personal finance coach. Return only insight bullet points, one per line, without numbering or markdown.',
          },
          { role: 'user', content: prompt },
        ],
        max_tokens: 400,
        temperature: 0.7,
      });

      const content = response.choices[0]?.message?.content ?? '';
      const insights = content
        .split('\n')
        .map((line) => line.replace(/^[-•*\d.)\s]+/, '').trim())
        .filter((line) => line.length > 0)
        .slice(0, 5);

      this.cache.set(cacheKey, { insights, expiresAt: Date.now() + this.ttlMs });
      return insights.length > 0 ? insights : this.generateFallbackInsights(summary);
    } catch (error) {
      console.warn(
        '[AiInsights] LLM request failed, using rule-based fallback:',
        error instanceof Error ? error.message : error,
      );
      return this.generateFallbackInsights(summary);
    }
  }

  private generateFallbackInsights(summary: InsightsSummary): string[] {
    const insights: string[] = [];

    if (summary.periodTotal === 0) {
      insights.push('No expenses recorded this period. Great job staying on track!');
      return insights;
    }

    if (summary.changePercent > 0) {
      insights.push(
        `You spent ${summary.changePercent}% more this ${summary.period} compared to the previous ${summary.period}.`,
      );
    } else if (summary.changePercent < 0) {
      insights.push(
        `You spent ${Math.abs(summary.changePercent)}% less this ${summary.period} compared to the previous ${summary.period}.`,
      );
    }

    if (summary.topCategory) {
      insights.push(
        `${summary.topCategory.name} is your top spending category at $${summary.topCategory.amount.toFixed(2)} (${summary.topCategory.percent}% of total).`,
      );
    }

    insights.push(`Your average daily spend is $${summary.averageDailySpend.toFixed(2)}.`);

    const overBudget = summary.budgetAlerts.filter((b) => b.isOverBudget);
    for (const alert of overBudget.slice(0, 2)) {
      insights.push(
        `You've exceeded your ${alert.category} budget by $${(alert.spent - alert.limit).toFixed(2)}.`,
      );
    }

    if (summary.biggestExpense) {
      insights.push(
        `Your largest expense was $${summary.biggestExpense.amount.toFixed(2)} for ${summary.biggestExpense.category}.`,
      );
    }

    return insights.slice(0, 5);
  }
}
