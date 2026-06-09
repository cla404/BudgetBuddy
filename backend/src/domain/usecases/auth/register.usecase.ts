import { ConflictError } from '../../errors/domain.error.js';
import type { AuthResult, CreateUserInput } from '../../entities/user.entity.js';
import type { CategoryRepository } from '../../repositories/category.repository.js';
import type { UserRepository } from '../../repositories/user.repository.js';
import type { PasswordService, TokenService } from '../../services/auth.service.js';

export class RegisterUseCase {
  constructor(
    private userRepo: UserRepository,
    private categoryRepo: CategoryRepository,
    private passwordService: PasswordService,
    private tokenService: TokenService,
  ) {}

  async execute(input: CreateUserInput): Promise<AuthResult> {
    const existing = await this.userRepo.findByEmail(input.email.toLowerCase());
    if (existing) {
      throw new ConflictError('Email already registered');
    }

    const passwordHash = await this.passwordService.hash(input.password);
    const user = await this.userRepo.create({
      ...input,
      email: input.email.toLowerCase(),
      passwordHash,
    });

    await this.categoryRepo.seedDefaultsForUser(user.id);

    const token = this.tokenService.sign({ userId: user.id, email: user.email });
    return { user, token };
  }
}
