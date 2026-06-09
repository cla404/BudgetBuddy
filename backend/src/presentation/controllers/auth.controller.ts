import type { Response } from 'express';
import { LoginUseCase } from '../../domain/usecases/auth/login.usecase.js';
import { GetCurrentUserUseCase } from '../../domain/usecases/auth/get-current-user.usecase.js';
import { RegisterUseCase } from '../../domain/usecases/auth/register.usecase.js';
import { loginSchema, registerSchema } from '../dto/schemas.js';
import type { AuthenticatedRequest } from '../middleware/auth.middleware.js';

export class AuthController {
  constructor(
    private registerUseCase: RegisterUseCase,
    private loginUseCase: LoginUseCase,
    private getCurrentUserUseCase: GetCurrentUserUseCase,
  ) {}

  register = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const input = registerSchema.parse(req.body);
    const result = await this.registerUseCase.execute(input);
    res.status(201).json(result);
  };

  login = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const input = loginSchema.parse(req.body);
    const result = await this.loginUseCase.execute(input);
    res.json(result);
  };

  me = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
    const user = await this.getCurrentUserUseCase.execute(req.userId!);
    res.json(user);
  };
}
