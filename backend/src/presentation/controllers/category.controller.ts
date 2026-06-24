import type { Response } from 'express';
import { CreateCategoryUseCase } from '../../domain/usecases/categories/create-category.usecase.js';
import { DeleteCategoryUseCase } from '../../domain/usecases/categories/delete-category.usecase.js';
import { GetCategoriesUseCase } from '../../domain/usecases/categories/get-categories.usecase.js';
import { createCategorySchema } from '../dto/schemas.js';
import type { AuthenticatedRequest } from '../middleware/auth.middleware.js';

export class CategoryController {
  constructor(
    private getCategoriesUseCase: GetCategoriesUseCase,
    private createCategoryUseCase: CreateCategoryUseCase,
    private deleteCategoryUseCase: DeleteCategoryUseCase,
  ) {}

  list = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const categories = await this.getCategoriesUseCase.execute(req.userId!);
    res.json(categories);
  };

  create = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const input = createCategorySchema.parse(req.body);
    const category = await this.createCategoryUseCase.execute({
      userId: req.userId!,
      name: input.name,
      icon: input.icon,
      color: input.color,
    });
    res.status(201).json(category);
  };

  delete = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    await this.deleteCategoryUseCase.execute(req.params.id as string, req.userId!);
    res.status(204).send();
  };
}
