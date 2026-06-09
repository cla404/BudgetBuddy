import type { CreateUserInput, User } from '../entities/user.entity.js';

export interface UserRepository {
  findByEmail(email: string): Promise<(User & { passwordHash: string }) | null>;
  findById(id: string): Promise<User | null>;
  create(input: CreateUserInput & { passwordHash: string }): Promise<User>;
}
