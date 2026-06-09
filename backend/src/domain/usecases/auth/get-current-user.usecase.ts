import { NotFoundError } from '../../errors/domain.error.js';
import type { User } from '../../entities/user.entity.js';
import type { UserRepository } from '../../repositories/user.repository.js';

export class GetCurrentUserUseCase {
  constructor(private userRepo: UserRepository) {}

  async execute(userId: string): Promise<User> {
    const user = await this.userRepo.findById(userId);
    if (!user) {
      throw new NotFoundError('User not found');
    }
    return user;
  }
}
