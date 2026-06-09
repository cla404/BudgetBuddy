import type { Response } from 'express';
import { GetCategoriesUseCase } from '../../domain/usecases/categories/get-categories.usecase.js';
import type { AuthenticatedRequest } from '../middleware/auth.middleware.js';

export class CategoryController {
  constructor(private getCategoriesUseCase: GetCategoriesUseCase) {}

  list = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const categories = await this.getCategoriesUseCase.execute(req.userId!);
    res.json(categories);
  };
}
