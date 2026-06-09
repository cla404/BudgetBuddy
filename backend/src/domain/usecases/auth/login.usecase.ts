import { UnauthorizedError } from '../../errors/domain.error.js';
import type { AuthResult } from '../../entities/user.entity.js';
import type { UserRepository } from '../../repositories/user.repository.js';
import type { PasswordService, TokenService } from '../../services/auth.service.js';

export interface LoginInput {
  email: string;
  password: string;
}

export class LoginUseCase {
  constructor(
    private userRepo: UserRepository,
    private passwordService: PasswordService,
    private tokenService: TokenService,
  ) {}

  async execute(input: LoginInput): Promise<AuthResult> {
    const user = await this.userRepo.findByEmail(input.email.toLowerCase());
    if (!user) {
      throw new UnauthorizedError('Invalid email or password');
    }

    const valid = await this.passwordService.compare(input.password, user.passwordHash);
    if (!valid) {
      throw new UnauthorizedError('Invalid email or password');
    }

    const { passwordHash: _, ...safeUser } = user;
    const token = this.tokenService.sign({ userId: safeUser.id, email: safeUser.email });
    return { user: safeUser, token };
  }
}
