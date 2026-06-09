import type { Response } from 'express';
import { GetInsightsUseCase } from '../../domain/usecases/insights/get-insights.usecase.js';
import { insightsQuerySchema } from '../dto/schemas.js';
import type { AuthenticatedRequest } from '../middleware/auth.middleware.js';

export class InsightsController {
  constructor(private getInsightsUseCase: GetInsightsUseCase) {}

  get = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const { period } = insightsQuerySchema.parse(req.query);
    const insights = await this.getInsightsUseCase.execute(req.userId!, period);
    res.json(insights);
  };
}
